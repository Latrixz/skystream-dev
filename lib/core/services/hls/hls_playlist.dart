/// Reads HLS playlists, as far as saving one to a file needs.
library;

/// Why a stream can't be saved.
enum HlsRefusal {
  /// Still being broadcast: it has no end to save up to.
  live,

  /// Copy protected.
  protected,

  /// Not a playlist, or one with nothing in it.
  unreadable,
}

class HlsRefused implements Exception {
  const HlsRefused(this.reason);
  final HlsRefusal reason;

  @override
  String toString() => 'HlsRefused(${reason.name})';
}

/// One quality of a stream.
class HlsVariant {
  const HlsVariant({
    required this.uri,
    this.bandwidth = 0,
    this.height = 0,
    this.audioGroup,
  });

  final Uri uri;

  /// Bits per second, or 0.
  final int bandwidth;

  /// Lines, or 0.
  final int height;
  final String? audioGroup;
}

/// Sound kept apart from the picture.
class HlsAudio {
  const HlsAudio({
    required this.uri,
    required this.group,
    this.language,
    this.isDefault = false,
  });

  final Uri uri;
  final String group;
  final String? language;
  final bool isDefault;
}

class HlsMaster {
  const HlsMaster({required this.variants, required this.audios});

  /// Best first.
  final List<HlsVariant> variants;
  final List<HlsAudio> audios;

  /// The sound to keep with [variant]: English, as the app's sources rank it,
  /// else the stream's own default, else its first; null when the picture's
  /// file carries it.
  HlsAudio? audioFor(HlsVariant variant) {
    final group = audios.where((a) => a.group == variant.audioGroup).toList();
    if (group.isEmpty) return null;
    for (final a in group) {
      final l = a.language?.toLowerCase() ?? '';
      if (l == 'en' || l == 'eng' || l.startsWith('en-')) return a;
    }
    for (final a in group) {
      if (a.isDefault) return a;
    }
    return group.first;
  }

  /// The best variant no taller than [maxHeight], else the smallest.
  HlsVariant pick(int? maxHeight) {
    if (maxHeight == null) return variants.first;
    for (final v in variants) {
      if (v.height <= maxHeight) return v;
    }
    return variants.last;
  }
}

class HlsRange {
  const HlsRange(this.start, this.length);
  final int start;
  final int length;

  String get header => 'bytes=$start-${start + length - 1}';
}

class HlsKey {
  const HlsKey(this.uri, this.iv);
  final Uri uri;

  /// 16 bytes, or null for the segment's sequence number.
  final List<int>? iv;
}

class HlsMap {
  const HlsMap(this.uri, this.range);
  final Uri uri;
  final HlsRange? range;

  bool same(HlsMap? o) =>
      o != null &&
      o.uri == uri &&
      o.range?.start == range?.start &&
      o.range?.length == range?.length;
}

class HlsSegment {
  const HlsSegment({
    required this.uri,
    required this.duration,
    required this.sequence,
    this.range,
    this.key,
    this.map,
    this.discontinuity = false,
  });

  final Uri uri;
  final double duration;
  final int sequence;
  final HlsRange? range;
  final HlsKey? key;

  /// The fragment header that goes before it, for fragmented MP4.
  final HlsMap? map;

  /// Its clock starts anew.
  final bool discontinuity;
}

class HlsMedia {
  const HlsMedia(this.segments);
  final List<HlsSegment> segments;

  double get duration => segments.fold(0, (sum, s) => sum + s.duration);

  /// Fragmented MP4 rather than MPEG-TS.
  bool get isFragmentedMp4 => segments.first.map != null;

  /// Where a byte-range playlist says every piece's size, their sum.
  int? get exactSize {
    var total = 0;
    for (final s in segments) {
      final r = s.range;
      if (r == null) return null;
      total += r.length;
    }
    return total;
  }

  /// The same for two answers about one video, and not for two videos.
  String get signature => [
    segments.length,
    isFragmentedMp4,
    for (final s in segments) (s.duration * 100).round(),
  ].join(',').hashCode32;
}

extension on String {
  /// FNV-1a: String.hashCode may change between runs.
  String get hashCode32 {
    var h = 0x811c9dc5;
    for (final c in codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xffffffff;
    }
    return h.toRadixString(16);
  }
}

bool looksLikePlaylist(String text) =>
    text.replaceFirst('﻿', '').trimLeft().startsWith('#EXTM3U');

bool isMasterPlaylist(String text) => text.contains('#EXT-X-STREAM-INF');

HlsMaster parseMaster(String text, Uri base) {
  final variants = <HlsVariant>[];
  final audios = <HlsAudio>[];
  Map<String, String>? pending;
  for (final line in _lines(text)) {
    if (line.startsWith('#EXT-X-STREAM-INF:')) {
      pending = _attributes(line);
    } else if (line.startsWith('#EXT-X-MEDIA:')) {
      final a = _attributes(line);
      final uri = a['URI'];
      if (a['TYPE'] == 'AUDIO' && uri != null) {
        audios.add(
          HlsAudio(
            uri: base.resolve(uri),
            group: a['GROUP-ID'] ?? '',
            language: a['LANGUAGE'],
            isDefault: a['DEFAULT'] == 'YES',
          ),
        );
      }
    } else if (line.startsWith('#EXT-X-SESSION-KEY:')) {
      _refuseProtected(_attributes(line));
    } else if (!line.startsWith('#') && pending != null) {
      final size = pending['RESOLUTION']?.toLowerCase().split('x');
      variants.add(
        HlsVariant(
          uri: base.resolve(line),
          bandwidth: int.tryParse(pending['BANDWIDTH'] ?? '') ?? 0,
          height: size?.length == 2 ? int.tryParse(size![1]) ?? 0 : 0,
          audioGroup: pending['AUDIO'],
        ),
      );
      pending = null;
    }
  }
  if (variants.isEmpty) throw const HlsRefused(HlsRefusal.unreadable);
  variants.sort((a, b) {
    final h = b.height.compareTo(a.height);
    return h != 0 ? h : b.bandwidth.compareTo(a.bandwidth);
  });
  return HlsMaster(variants: variants, audios: audios);
}

HlsMedia parseMedia(String text, Uri base) {
  final segments = <HlsSegment>[];
  var sequence = 0;
  var duration = 0.0;
  var discontinuity = false;
  var ended = false;
  HlsKey? key;
  HlsMap? map;
  HlsRange? range;
  // A range with no start goes on from the one before, in the same file.
  final lastEnd = <Uri, int>{};
  (int, int?)? pendingRange;
  for (final line in _lines(text)) {
    if (line.startsWith('#EXTINF:')) {
      duration =
          double.tryParse(line.substring(8).split(',').first.trim()) ?? 0;
    } else if (line.startsWith('#EXT-X-MEDIA-SEQUENCE:')) {
      sequence = int.tryParse(line.split(':').last.trim()) ?? 0;
    } else if (line == '#EXT-X-DISCONTINUITY') {
      discontinuity = true;
    } else if (line.startsWith('#EXT-X-ENDLIST')) {
      ended = true;
    } else if (line.startsWith('#EXT-X-KEY:')) {
      final a = _attributes(line);
      _refuseProtected(a);
      final uri = a['URI'];
      key = a['METHOD'] == 'NONE' || uri == null
          ? null
          : HlsKey(base.resolve(uri), _iv(a['IV']));
    } else if (line.startsWith('#EXT-X-MAP:')) {
      final a = _attributes(line);
      final uri = a['URI'];
      if (uri != null) {
        final r = _range(a['BYTERANGE']);
        map = HlsMap(
          base.resolve(uri),
          r == null ? null : HlsRange(r.$2 ?? 0, r.$1),
        );
      }
    } else if (line.startsWith('#EXT-X-BYTERANGE:')) {
      pendingRange = _range(line.substring(17));
    } else if (!line.startsWith('#')) {
      final uri = base.resolve(line);
      range = null;
      final r = pendingRange;
      if (r != null) {
        final start = r.$2 ?? lastEnd[uri] ?? 0;
        range = HlsRange(start, r.$1);
        lastEnd[uri] = start + r.$1;
      }
      segments.add(
        HlsSegment(
          uri: uri,
          duration: duration,
          sequence: sequence,
          range: range,
          key: key,
          map: map,
          discontinuity: discontinuity,
        ),
      );
      sequence++;
      duration = 0;
      discontinuity = false;
      pendingRange = null;
    }
  }
  if (segments.isEmpty) throw const HlsRefused(HlsRefusal.unreadable);
  if (!ended) throw const HlsRefused(HlsRefusal.live);
  return HlsMedia(segments);
}

/// Plain AES-128, whose key the server hands to every player, is part of HLS;
/// anything else is copy protection and is left alone.
void _refuseProtected(Map<String, String> a) {
  final method = a['METHOD'] ?? 'NONE';
  final format = a['KEYFORMAT'] ?? 'identity';
  if (method == 'NONE') return;
  if (method != 'AES-128' || format != 'identity') {
    throw const HlsRefused(HlsRefusal.protected);
  }
}

Iterable<String> _lines(String text) sync* {
  for (final raw in text.replaceFirst('﻿', '').split('\n')) {
    final line = raw.trim();
    if (line.isNotEmpty) yield line;
  }
}

final _attribute = RegExp(r'([A-Z0-9-]+)=("[^"]*"|[^,]*)');

Map<String, String> _attributes(String line) => {
  for (final m in _attribute.allMatches(line.substring(line.indexOf(':') + 1)))
    m[1]!: m[2]!.startsWith('"')
        ? m[2]!.substring(1, m[2]!.length - 1)
        : m[2]!.trim(),
};

(int, int?)? _range(String? value) {
  if (value == null) return null;
  final parts = value.trim().split('@');
  final length = int.tryParse(parts.first);
  if (length == null || length <= 0) return null;
  return (length, parts.length > 1 ? int.tryParse(parts[1]) : null);
}

List<int>? _iv(String? value) {
  if (value == null) return null;
  var hex = value.toLowerCase().replaceFirst('0x', '');
  if (hex.length > 32) return null;
  hex = hex.padLeft(32, '0');
  final out = <int>[];
  for (var i = 0; i < 32; i += 2) {
    final b = int.tryParse(hex.substring(i, i + 2), radix: 16);
    if (b == null) return null;
    out.add(b);
  }
  return out;
}
