/// Saves an HLS stream as one file (two when its sound is kept apart), piece
/// by piece, and picks up where it stopped.
library;

import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'hls_playlist.dart';
import 'hls_segments.dart';

/// Gets [uri], or only [range] of it. Throws when it can't.
typedef HlsFetch = Future<Uint8List> Function(Uri uri, HlsRange? range);

/// A playlist's text, and the address it finally came from.
typedef HlsFetchText = Future<(String, Uri)> Function(Uri uri);

/// Thrown by [HlsDownload.run] after [HlsDownload.stop].
class HlsStopped implements Exception {
  const HlsStopped();
}

/// Thrown by an [HlsFetch] when the server asks to be left alone for a while.
class HlsBusy implements Exception {
  const HlsBusy([this.wait]);

  /// How long it asked for, when it said.
  final Duration? wait;

  @override
  String toString() => 'the server is limiting downloads';
}

/// What to save of a stream.
class HlsPlan {
  const HlsPlan({
    required this.video,
    this.audio,
    this.height = 0,
    this.bandwidth = 0,
  });

  final HlsMedia video;
  final HlsMedia? audio;
  final int height;
  final int bandwidth;

  String get extension => video.isFragmentedMp4 ? '.mp4' : '.ts';

  /// In bytes; null when nothing says.
  int? get estimatedSize =>
      video.exactSize ??
      (bandwidth > 0 ? (bandwidth * video.duration / 8).round() : null);

  /// The same for two answers about one video in one quality.
  String get signature => [video.signature, audio?.signature, height].join('-');
}

/// The heights a stream offers, best first; empty when it doesn't say.
Future<List<int>> hlsHeights(Uri uri, HlsFetchText fetch) async {
  final (text, base) = await fetch(uri);
  if (!looksLikePlaylist(text)) throw const HlsRefused(HlsRefusal.unreadable);
  if (!isMasterPlaylist(text)) return const [];
  return {
    for (final v in parseMaster(text, base).variants)
      if (v.height > 0) v.height,
  }.toList();
}

Future<HlsPlan> planHls(Uri uri, HlsFetchText fetch, {int? maxHeight}) async {
  final (text, base) = await fetch(uri);
  if (!looksLikePlaylist(text)) throw const HlsRefused(HlsRefusal.unreadable);
  if (!isMasterPlaylist(text)) {
    return HlsPlan(video: _checked(parseMedia(text, base)));
  }
  final master = parseMaster(text, base);
  final variant = master.pick(maxHeight);
  final audio = master.audioFor(variant);
  Future<HlsMedia> media(Uri u) async {
    final (t, b) = await fetch(u);
    if (!looksLikePlaylist(t) || isMasterPlaylist(t)) {
      throw const HlsRefused(HlsRefusal.unreadable);
    }
    return _checked(parseMedia(t, b));
  }

  return HlsPlan(
    video: await media(variant.uri),
    audio: audio == null ? null : await media(audio.uri),
    height: variant.height,
    bandwidth: variant.bandwidth,
  );
}

/// One fragment header per file: a second one can't be joined on.
HlsMedia _checked(HlsMedia media) {
  final first = media.segments.first.map;
  for (final s in media.segments) {
    final same = first == null ? s.map == null : first.same(s.map);
    if (!same) throw const HlsRefused(HlsRefusal.unreadable);
  }
  return media;
}

/// The sound saved beside [videoPath], when it has any of its own.
File? savedAudioOf(String videoPath) {
  final stem = _stem(videoPath);
  for (final ext in const ['.m4a', '.aac', '.ts']) {
    final f = File('$stem.audio$ext');
    if (f.existsSync()) return f;
  }
  return null;
}

/// The subtitle files saved beside [videoPath], with what each is called.
List<(File, String)> savedSubtitlesOf(String videoPath) {
  final stem = _stem(videoPath);
  final prefix = '$stem.sub.';
  final dir = File(videoPath).parent;
  if (!dir.existsSync()) return const [];
  final out = <(File, String)>[];
  for (final f in dir.listSync().whereType<File>()) {
    if (!f.path.startsWith(prefix)) continue;
    final name = f.path.substring(prefix.length);
    final dot = name.lastIndexOf('.');
    out.add((f, dot > 0 ? name.substring(0, dot) : name));
  }
  out.sort((a, b) => a.$1.path.compareTo(b.$1.path));
  return out;
}

/// Removes what is being saved for [videoPath] and, with [finished], the sound
/// and subtitles saved beside it.
Future<void> deleteBeside(String videoPath, {required bool finished}) async {
  final stem = _stem(videoPath);
  final dir = File(videoPath).parent;
  if (!await dir.exists()) return;
  await for (final f in dir.list()) {
    if (f is! File || !f.path.startsWith('$stem.')) continue;
    final rest = f.path.substring(stem.length + 1);
    final mine =
        rest.startsWith('part.') ||
        (finished && (rest.startsWith('audio.') || rest.startsWith('sub.')));
    if (mine) await f.delete().catchError((_) => f);
  }
}

String _stem(String path) {
  final slash = path.lastIndexOf(RegExp(r'[/\\]'));
  final dot = path.lastIndexOf('.');
  return dot > slash ? path.substring(0, dot) : path;
}

class HlsDownload {
  HlsDownload({
    required this.plan,
    required this.path,
    required this.fetch,
    this.parallel = 2,
    this.retries = 6,
    this.retryDelay = const Duration(seconds: 2),
    this.pace = Duration.zero,
    this.busyLimit = 60,
    this.onProgress,
  });

  final HlsPlan plan;

  /// Where the finished video goes.
  final String path;
  final HlsFetch fetch;

  /// How many pieces to get at once, until the server says it is too many.
  final int parallel;
  final int retries;
  final Duration retryDelay;

  /// The least time between one request and the next.
  final Duration pace;

  /// How many waits in a row, with no piece in between, before giving up.
  final int busyLimit;

  /// The part done, 0 to 1, and the bytes saved.
  final void Function(double progress, int bytes)? onProgress;

  bool _stopped = false;
  late int _atOnce = parallel;
  int _waits = 0;
  late Duration _pace = pace;
  DateTime _nextAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// Nothing is asked for before this.
  DateTime _quietUntil = DateTime.fromMillisecondsSinceEpoch(0);
  final Map<Uri, Future<Uint8List>> _keys = {};
  late final List<_Track> _tracks = [
    _Track('video', plan.video),
    if (plan.audio case final audio?) _Track('audio', audio),
  ];

  String get _partStem => '${_stem(path)}.part';
  File get _stateFile => File('$_partStem.json');

  /// Stops after the piece being written; what's saved stays, to go on from.
  void stop() => _stopped = true;

  Future<void> run() async {
    await Directory(File(path).parent.path).create(recursive: true);
    await _restore();
    _report();
    for (final track in _tracks) {
      await _save(track);
    }
    for (final track in _tracks) {
      final target = track.name == 'video'
          ? path
          : '${_stem(path)}.audio.${track.kind}';
      await File(_partOf(track)).rename(target);
    }
    if (await _stateFile.exists()) await _stateFile.delete();
  }

  String _partOf(_Track t) => '$_partStem.${t.name}';

  Future<void> _restore() async {
    try {
      final state = jsonDecode(await _stateFile.readAsString()) as Map;
      if (state['signature'] != plan.signature) return;
      final saved = state['tracks'] as Map;
      for (final t in _tracks) {
        final s = saved[t.name] as Map?;
        if (s == null) continue;
        final bytes = s['bytes'] as int;
        final part = File(_partOf(t));
        if (!await part.exists() || await part.length() < bytes) continue;
        t
          ..done = s['done'] as int
          ..bytes = bytes
          ..kind = s['kind'] as String
          ..clock = TsClock(
            base: s['base'] as int?,
            offset: s['offset'] as int,
          );
      }
    } catch (_) {
      // Nothing to go on from.
    }
  }

  Future<void> _remember() async {
    final temp = File('${_stateFile.path}.new');
    await temp.writeAsString(
      jsonEncode({
        'signature': plan.signature,
        'tracks': {
          for (final t in _tracks)
            t.name: {
              'done': t.done,
              'bytes': t.bytes,
              'kind': t.kind,
              'base': t.clock.base,
              'offset': t.clock.offset,
            },
        },
      }),
    );
    await temp.rename(_stateFile.path);
  }

  void _report() {
    final total = _tracks.fold(0.0, (sum, t) => sum + t.weight);
    final done = _tracks.fold(0.0, (sum, t) => sum + t.weightDone);
    onProgress?.call(
      total == 0 ? 0 : (done / total).clamp(0, 1),
      _tracks.fold(0, (sum, t) => sum + t.bytes),
    );
  }

  Future<void> _save(_Track t) async {
    final segments = t.media.segments;
    final out = await File(_partOf(t)).open(mode: FileMode.writeOnlyAppend);
    final ahead = Queue<Future<(Uint8List?, Object?)>>();
    try {
      await out.truncate(t.bytes);
      await out.setPosition(t.bytes);
      if (t.done == 0 && t.bytes == 0) {
        final map = segments.first.map;
        if (map != null) {
          t.kind = 'm4a';
          final head = await _get(map.uri, map.range);
          await out.writeFrom(head);
          t.bytes = head.length;
        }
      }
      var next = t.done;
      var elapsed = 0.0;
      for (var i = 0; i < t.done; i++) {
        elapsed += segments[i].duration;
      }
      while (t.done < segments.length) {
        if (_stopped) throw const HlsStopped();
        while (ahead.length < _atOnce && next < segments.length) {
          final segment = segments[next++];
          ahead.add(
            _piece(segment).then<(Uint8List?, Object?)>(
              (d) => (d, null),
              onError: (Object e) => (null, e),
            ),
          );
        }
        final (got, error) = await ahead.removeFirst();
        if (_stopped) throw const HlsStopped();
        if (got == null) throw error!;
        final segment = segments[t.done];
        var data = got;
        if (segment.map == null) {
          data = trimToTs(data);
          if (isTs(data)) {
            // Its own copy: the clock is changed in place.
            data = Uint8List.fromList(data);
            t.clock.apply(
              data,
              elapsed,
              discontinuity: segment.discontinuity && t.done > 0,
            );
            if (t.done == 0) t.kind = 'ts';
          } else if (t.name == 'audio' && _isPackedAudio(data)) {
            if (t.done == 0) t.kind = 'aac';
          } else {
            throw const FormatException('a piece is not video');
          }
        }
        await out.writeFrom(data);
        await out.flush();
        t
          ..bytes += data.length
          ..done += 1;
        elapsed += segment.duration;
        await _remember();
        _report();
      }
    } finally {
      await out.close();
      for (final f in ahead) {
        unawaited(f);
      }
    }
  }

  static bool _isPackedAudio(Uint8List d) =>
      d.length > 3 &&
      ((d[0] == 0x49 && d[1] == 0x44 && d[2] == 0x33) ||
          (d[0] == 0xff && (d[1] & 0xe0) == 0xe0) ||
          (d[0] == 0x0b && d[1] == 0x77));

  Future<Uint8List> _piece(HlsSegment s) async {
    final data = await _get(s.uri, s.range);
    final key = s.key;
    if (key == null) return data;
    final secret = await (_keys[key.uri] ??= _get(key.uri, null));
    if (secret.length != 16) throw const FormatException('unusable key');
    final iv = key.iv == null
        ? ivForSequence(s.sequence)
        : Uint8List.fromList(key.iv!);
    // Seconds of work on a phone: not on the thread that draws.
    return Isolate.run(() => decryptSegment(data, secret, iv));
  }

  void _slowDown() {
    if (_atOnce > 1) _atOnce--;
    if (pace > Duration.zero && _pace < pace * 4) _pace += pace ~/ 2;
  }

  /// Waits out what the server asked for, and for its turn, in steps, so a
  /// stop is prompt.
  Future<void> _quiet() async {
    while (!_stopped) {
      final now = DateTime.now();
      final at = _nextAt.isAfter(_quietUntil) ? _nextAt : _quietUntil;
      final left = at.difference(now);
      if (left <= Duration.zero) {
        _nextAt = now.add(_pace);
        return;
      }
      const step = Duration(milliseconds: 250);
      await Future<void>.delayed(left < step ? left : step);
    }
  }

  Future<Uint8List> _get(Uri uri, HlsRange? range) async {
    for (var attempt = 0; ; attempt++) {
      await _quiet();
      if (_stopped) throw const HlsStopped();
      try {
        final data = await fetch(uri, range);
        if (data.isEmpty) throw const FormatException('an empty piece');
        _waits = 0;
        return data;
      } on HlsStopped {
        rethrow;
      } on HlsBusy catch (e) {
        // Not a failure: wait as asked, all of us, and then ask for less.
        if (_stopped) throw const HlsStopped();
        attempt--;
        if (DateTime.now().isBefore(_quietUntil)) continue;
        if (++_waits > busyLimit) rethrow;
        _slowDown();
        final asked = e.wait ?? retryDelay * min(1 << min(_waits, 5), 30);
        _quietUntil = DateTime.now().add(
          asked > const Duration(minutes: 2)
              ? const Duration(minutes: 2)
              : asked,
        );
      } catch (_) {
        if (attempt >= retries || _stopped) rethrow;
        // Many servers refuse or cut off whoever asks too fast, rather than
        // say so: ease off before asking again.
        _slowDown();
        final wait = retryDelay * min(1 << attempt, 15);
        final until = DateTime.now().add(wait);
        if (until.isAfter(_quietUntil)) _quietUntil = until;
      }
    }
  }
}

class _Track {
  _Track(this.name, this.media);

  final String name;
  final HlsMedia media;
  int done = 0;
  int bytes = 0;
  String kind = 'ts';
  TsClock clock = TsClock();

  /// Sound is about a tenth of a stream.
  double get _share => name == 'audio' ? 0.1 : 1;
  double get weight => _share * media.segments.length;
  double get weightDone => _share * done;
}
