import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:background_downloader/background_downloader.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../logger/app_logger.dart';
import 'hls_download.dart';
import 'hls_playlist.dart';

/// The streams being saved, as download tasks like any other: they report
/// through [onUpdate] and live in the downloader's own database, so the
/// Downloads list shows and steers them.
///
/// The database keeps them as paused until they finish. A task it has as
/// running is one the downloader restarts itself after the app was killed,
/// and it would save the playlist's text.
class HlsQueue {
  HlsQueue({
    required Dio dio,
    required void Function(TaskUpdate update) onUpdate,
    required int Function() maxConcurrent,
    required void Function(Task task, Object error) onProblem,
  }) : _dio = dio,
       _onUpdate = onUpdate,
       _maxConcurrent = maxConcurrent,
       _onProblem = onProblem;

  /// Marks a task as ours; the height asked for follows it, as a task keeps
  /// its group over a restart.
  static const String _group = 'hls';

  final Dio _dio;
  final void Function(TaskUpdate update) _onUpdate;
  final int Function() _maxConcurrent;

  /// A download stopped by itself.
  final void Function(Task task, Object error) _onProblem;

  final Map<String, _Job> _jobs = {};

  /// A Retry-After header, in seconds or as a date. A second more than asked:
  /// the server's count is rounded down.
  @visibleForTesting
  static Duration? retryAfter(String? value) {
    if (value == null) return null;
    final seconds = int.tryParse(value.trim());
    if (seconds != null) return Duration(seconds: max(0, seconds) + 1);
    try {
      final left = HttpDate.parse(value).difference(DateTime.now());
      return (left.isNegative ? Duration.zero : left) +
          const Duration(seconds: 1);
    } catch (_) {
      return null;
    }
  }

  /// Stopped ones still letting go of their files.
  final Map<String, Future<void>> _ending = {};

  /// Too many requests, overloaded, over its bandwidth.
  static const Set<int> _busyCodes = {429, 503, 509};

  static String groupFor(int? maxHeight) =>
      maxHeight == null ? _group : '$_group:$maxHeight';

  static bool owns(Task task) =>
      task.group == _group || task.group.startsWith('$_group:');

  static int? heightOf(Task task) =>
      owns(task) ? int.tryParse(task.group.split(':').last) : null;

  bool isActive(String taskId) => _jobs.containsKey(taskId);

  /// Reads what [url] offers; throws [HlsRefused] when it can't be saved.
  Future<List<int>> heights(String url, Map<String, String>? headers) =>
      hlsHeights(Uri.parse(url), _text(headers));

  Future<HlsPlan> plan(
    String url,
    Map<String, String>? headers, {
    int? maxHeight,
  }) => planHls(Uri.parse(url), _text(headers), maxHeight: maxHeight);

  /// Starts, or goes on with, [task].
  Future<void> start(DownloadTask task) async {
    if (_jobs.containsKey(task.taskId)) return;
    final record = await FileDownloader().database.recordForId(task.taskId);
    final job = _Job(task, record?.progress ?? 0);
    _jobs[task.taskId] = job;
    await _store(job, TaskStatus.paused);
    _onUpdate(TaskProgressUpdate(task, job.progress));
    _onUpdate(TaskStatusUpdate(task, TaskStatus.enqueued));
    _pump();
  }

  /// Stops [taskId], keeping what's saved. False when it isn't ours.
  Future<bool> pause(String taskId) async {
    final job = _jobs.remove(taskId);
    if (job == null) return false;
    _end(job);
    await _store(job, TaskStatus.paused);
    _onUpdate(TaskStatusUpdate(job.task, TaskStatus.paused));
    _pump();
    return true;
  }

  /// Stops [task] and removes what it saved so far.
  Future<void> cancel(Task task) async {
    final job = _jobs.remove(task.taskId);
    if (job != null) _end(job);
    await _ending[task.taskId];
    final path = await task.filePath();
    await deleteBeside(path, finished: !await File(path).exists());
    _pump();
  }

  /// Stops them all, to go on from after a restart.
  void stopAll() {
    for (final job in _jobs.values.toList()) {
      job.stop();
    }
    _jobs.clear();
  }

  void _end(_Job job) {
    job.stop();
    final finished = job.finished;
    if (finished == null) return;
    final id = job.task.taskId;
    final ending = _ending[id] = finished;
    unawaited(
      ending.whenComplete(() {
        if (identical(_ending[id], ending)) _ending.remove(id);
      }),
    );
  }

  void _pump() {
    final active = _jobs.values.where((j) => j.running);
    var running = active.length;
    // One at a time from a site: several at once is what gets them stopped.
    final sites = {for (final j in active) j.site};
    for (final job in _jobs.values.toList()) {
      if (running >= _maxConcurrent()) return;
      if (job.running || !sites.add(job.site)) continue;
      job.running = true;
      running++;
      job.finished = _run(job);
    }
  }

  Future<void> _run(_Job job) async {
    final task = job.task;
    final headers = task.headers;
    try {
      await _ending[task.taskId];
      if (job.stopped) return;
      _onUpdate(TaskStatusUpdate(task, TaskStatus.running));
      final plan = await this.plan(
        task.url,
        headers,
        maxHeight: heightOf(task),
      );
      if (job.stopped) return;
      final download = HlsDownload(
        plan: plan,
        path: await task.filePath(),
        // Gentle: a server that feels rushed stops answering altogether.
        pace: const Duration(milliseconds: 250),
        fetch: (uri, range) => _bytes(uri, headers, range, job.cancel),
        onProgress: (progress, bytes) => _progress(job, plan, progress, bytes),
      );
      job.download = download;
      if (job.stopped) return;
      await download.run();
      _jobs.remove(task.taskId);
      await _store(job, TaskStatus.complete, 1);
      _onUpdate(TaskProgressUpdate(task, 1, job.bytes));
      _onUpdate(TaskStatusUpdate(task, TaskStatus.complete));
    } catch (error, stack) {
      // Paused or removed: whoever did it said so.
      if (job.stopped) return;
      talker.error('HLS download of "${task.filename}" stopped', error, stack);
      _jobs.remove(task.taskId);
      // Kept as paused, with everything saved so far, rather than failed.
      await _store(job, TaskStatus.paused);
      _onUpdate(TaskStatusUpdate(task, TaskStatus.paused));
      _onProblem(task, error);
    } finally {
      _pump();
    }
  }

  void _progress(_Job job, HlsPlan plan, double progress, int bytes) {
    if (job.stopped) return;
    job
      ..progress = progress
      ..bytes = bytes;
    final now = DateTime.now();
    final since = now.difference(job.sampledAt).inMilliseconds;
    if (since < 500 && progress < 1) return;
    if (job.sampledBytes >= 0 && since > 0) {
      final speed = (bytes - job.sampledBytes) / since / 1000;
      job.speed = job.speed < 0 ? speed : job.speed * 0.7 + speed * 0.3;
    }
    job
      ..sampledAt = now
      ..sampledBytes = bytes;
    final total = progress > 0.02
        ? (bytes / progress).round()
        : plan.estimatedSize ?? -1;
    final left = total > 0 && job.speed > 0
        ? Duration(seconds: ((total - bytes) / (job.speed * 1e6)).round())
        : const Duration(seconds: -1);
    // 1 means finished to whoever listens, and the files are yet to be named.
    final shown = progress.clamp(0.0, 0.999);
    _onUpdate(TaskProgressUpdate(job.task, shown, total, job.speed, left));
    if (now.difference(job.storedAt) > const Duration(seconds: 5)) {
      job.storedAt = now;
      unawaited(_store(job, TaskStatus.paused));
    }
  }

  Future<void> _store(_Job job, TaskStatus status, [double? progress]) =>
      FileDownloader().database.updateRecord(
        TaskRecord(
          job.task,
          status,
          progress ?? job.progress,
          job.bytes > 0 && (progress ?? job.progress) > 0
              ? (job.bytes / (progress ?? job.progress)).round()
              : -1,
        ),
      );

  HlsFetchText _text(Map<String, String>? headers) => (uri) async {
    final r = await _dio.getUri<String>(
      uri,
      options: Options(headers: headers, responseType: ResponseType.plain),
    );
    return (r.data ?? '', r.realUri);
  };

  Future<Uint8List> _bytes(
    Uri uri,
    Map<String, String> headers,
    HlsRange? range,
    CancelToken cancel,
  ) async {
    final r = await _dio.getUri<ResponseBody>(
      uri,
      cancelToken: cancel,
      options: Options(
        headers: {...headers, 'Range': ?range?.header},
        responseType: ResponseType.stream,
        receiveTimeout: const Duration(seconds: 30),
        validateStatus: (s) => s != null && (s < 300 || _busyCodes.contains(s)),
      ),
    );
    if (_busyCodes.contains(r.statusCode)) {
      unawaited(r.data!.stream.listen(null).cancel());
      throw HlsBusy(retryAfter(r.headers.value('retry-after')));
    }
    if (range != null && r.statusCode != HttpStatus.partialContent) {
      // The whole file, perhaps gigabytes, for every piece of it.
      unawaited(r.data!.stream.listen(null).cancel());
      throw const HttpException('the server ignored the byte range');
    }
    final out = BytesBuilder(copy: false);
    // The whole piece, not only its first byte, has to come in good time.
    await for (final chunk in r.data!.stream.timeout(
      const Duration(seconds: 30),
    )) {
      out.add(chunk);
    }
    final bytes = out.takeBytes();
    final wanted = range?.length;
    if (wanted != null && bytes.length != wanted) {
      throw HttpException('got ${bytes.length} of $wanted bytes');
    }
    final length = int.tryParse(r.headers.value('content-length') ?? '');
    final packed = r.headers.value('content-encoding') != null;
    if (length != null && !packed && bytes.length < length) {
      throw HttpException('got ${bytes.length} of $length bytes');
    }
    return bytes;
  }
}

class _Job {
  _Job(this.task, this.progress);

  final DownloadTask task;
  String get site => Uri.tryParse(task.url)?.host ?? task.url;
  final CancelToken cancel = CancelToken();
  HlsDownload? download;
  Future<void>? finished;
  bool running = false;
  bool stopped = false;
  double progress;
  int bytes = 0;
  double speed = -1;
  int sampledBytes = -1;
  DateTime sampledAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime storedAt = DateTime.now();

  void stop() {
    stopped = true;
    download?.stop();
    cancel.cancel();
  }
}
