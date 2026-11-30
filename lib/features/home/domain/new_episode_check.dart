import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/entity/multimedia_item.dart';
import '../../../core/extensions/base_provider.dart';
import '../../../core/extensions/extension_manager.dart';
import '../../../core/extensions/provider_lookup.dart';
import '../../../core/logger/app_logger.dart';
import '../../../core/storage/episode_watch_repository.dart';
import '../../../core/storage/history_repository.dart';
import '../../../core/storage/storage_service.dart';
import '../../library/presentation/history_provider.dart';
import '../../player/domain/caught_up.dart';
import '../../player/domain/playback_progress.dart';

final newEpisodeCheckProvider = Provider<NewEpisodeCheck>(
  (ref) => NewEpisodeCheck(
    history: () => ref.read(watchHistoryProvider),
    provider: (id) => providerNamed(
      ref.read(extensionManagerProvider.notifier).getAllProviders(),
      id,
    ),
    isWatched: (mainUrl, e) =>
        ref.read(episodeWatchRepositoryProvider).isWatched(mainUrl, e),
    moveOn: (item, next) async {
      await rollForwardHistory(read: ref.read, item: item, next: next);
      await ref.read(historyRepositoryProvider).markNewEpisode(item.url);
      ref.read(watchHistoryProvider.notifier).refresh();
    },
    readChecks: () => ref.read(storageServiceProvider).getString(_kChecks),
    saveChecks: (v) => ref.read(storageServiceProvider).setString(_kChecks, v),
  ),
);

const _kChecks = 'new_episode_checks_v1';

/// Asks the sources of the caught-up shows in Continue Watching whether their
/// next episode is out, and moves the ones that have it on to it.
///
/// One show at a time and each at most every six hours, so a list of weekly
/// shows costs a few page loads a day.
class NewEpisodeCheck {
  NewEpisodeCheck({
    required this.history,
    required this.provider,
    required this.isWatched,
    required this.moveOn,
    required this.readChecks,
    required this.saveChecks,
    this.now = DateTime.now,
  });

  static const Duration every = Duration(hours: 6);
  static const Duration timeout = Duration(seconds: 40);
  static const int perRun = 12;

  final List<HistoryItem> Function() history;
  final SkyStreamProvider? Function(String id) provider;
  final bool Function(String mainUrl, Episode episode) isWatched;
  final Future<void> Function(MultimediaItem item, Episode next) moveOn;
  final String? Function() readChecks;
  final Future<void> Function(String value) saveChecks;
  final DateTime Function() now;

  bool _running = false;

  /// [busy] stops the run: a video started playing, or the screen went away.
  Future<void> run({required bool Function() busy}) async {
    if (_running || busy()) return;
    _running = true;
    try {
      final at = now().millisecondsSinceEpoch;
      final waiting = [
        for (final h in history())
          if (h.caughtUp) h,
      ];
      final checks = _checks();
      // A show that left the list has no reason to be remembered.
      final urls = {for (final h in waiting) h.item.url};
      checks.removeWhere((url, _) => !urls.contains(url));
      var asked = 0;
      for (final h in waiting) {
        if (busy() || asked >= perRun) break;
        final id = h.item.provider;
        if (id == null) continue;
        final last = checks[h.item.url] ?? 0;
        if (last <= at && at - last < every.inMilliseconds) continue;
        final source = provider(id);
        // Not here, or still loading: asked again on the next run.
        if (source == null) continue;
        asked++;
        checks[h.item.url] = at;
        await saveChecks(jsonEncode(checks));
        await _check(h, source);
      }
    } catch (e, st) {
      talker.error('Looking for new episodes failed', e, st);
    } finally {
      _running = false;
    }
  }

  Future<void> _check(HistoryItem h, SkyStreamProvider source) async {
    try {
      final details = await source.getDetails(h.item.url).timeout(timeout);
      // Watched, removed or moved on meanwhile, here or on another device.
      final still = history().any(
        (o) =>
            o.item.url == h.item.url &&
            o.caughtUp &&
            o.lastEpisodeUrl == h.lastEpisodeUrl,
      );
      if (!still) return;
      // The type it was saved under: a source can say a show with one episode
      // out is a film.
      final show = details.copyWith(contentType: h.item.contentType);
      final next = episodeOutSince(
        item: show,
        episodeUrl: h.lastEpisodeUrl,
        season: h.season,
        episode: h.episode,
        isWatched: (e) => isWatched(h.item.url, e),
        now: now(),
      );
      if (next == null) return;
      talker.info('New episode of ${h.item.title}: ${next.name}');
      await moveOn(
        show.copyWith(
          title: h.item.title,
          url: h.item.url,
          provider: h.item.provider,
          posterUrl: show.posterUrl.isEmpty ? h.item.posterUrl : null,
          bannerUrl: show.bannerUrl ?? h.item.bannerUrl,
          tmdbId: show.tmdbId ?? h.item.tmdbId,
          imdbId: show.imdbId ?? h.item.imdbId,
        ),
        next,
      );
    } catch (e) {
      talker.info('New episode check of ${h.item.title}: $e');
    }
  }

  Map<String, int> _checks() {
    try {
      final raw = jsonDecode(readChecks() ?? '{}') as Map;
      return {
        for (final e in raw.entries)
          if (e.value is int) '${e.key}': e.value as int,
      };
    } catch (_) {
      return {};
    }
  }
}

/// Whether Continue Watching still shows [h].
///
/// A caught-up show whose source never says if it has ended goes after a month
/// without a new episode. Only from the row: its place is kept.
bool showsInContinueWatching(HistoryItem h, DateTime now) =>
    !h.caughtUp ||
    h.item.status != ShowStatus.unknown ||
    now.difference(DateTime.fromMillisecondsSinceEpoch(h.timestamp)) <
        const Duration(days: 30);
