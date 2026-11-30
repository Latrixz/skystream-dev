import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/storage/history_repository.dart';
import '../../../../core/domain/entity/multimedia_item.dart';
import '../../settings/presentation/general_settings_provider.dart';
import '../../sync/cloud_sync.dart';

export '../../../../core/storage/history_repository.dart' show HistoryItem;

part 'history_provider.g.dart';

@Riverpod(keepAlive: true)
class WatchHistory extends _$WatchHistory {
  @override
  List<HistoryItem> build() {
    void onRemote() => refresh();
    CloudSync.instance.remoteChanges.addListener(onRemote);
    ref.onDispose(
      () => CloudSync.instance.remoteChanges.removeListener(onRemote),
    );
    final repository = ref.watch(historyRepositoryProvider);
    return latestPerTitle(repository.getWatchHistory());
  }

  void refresh() {
    // The writes before a refresh are awaited, and the provider can be disposed meanwhile
    // (the app closing while the player saves its position).
    if (!ref.mounted) return;
    final repository = ref.read(historyRepositoryProvider);
    state = latestPerTitle(repository.getWatchHistory());
  }

  Future<void> clearAllHistory() async {
    final repository = ref.read(historyRepositoryProvider);
    await repository.clearAllHistory();
    refresh();
  }

  /// Removes the title, with its entries from other sources that the list
  /// folds away (see [latestPerTitle]), or the next one would take its place.
  Future<void> removeFromHistory(String url) async {
    final repository = ref.read(historyRepositoryProvider);
    final all = repository.getWatchHistory();
    final removed = all.where((h) => h.item.url == url).toList();
    final keys = removed.map((h) => historyTitleKey(h.item.title)).toSet();
    final urls = {
      url,
      for (final h in all)
        if (keys.contains(historyTitleKey(h.item.title))) h.item.url,
    };
    for (final u in urls) {
      await repository.removeFromHistory(u);
    }
    refresh();
  }

  Future<void> updateHistoryItemTimestampAndPosition(
    HistoryItem item,
    int timestamp,
    int position,
  ) async {
    final repository = ref.read(historyRepositoryProvider);
    await repository.updateHistoryItemTimestampAndPosition(
      item,
      timestamp,
      position,
    );
    refresh();
  }

  Future<void> saveProgress(
    MultimediaItem item,
    int position,
    int duration, {
    String? lastStreamUrl,
    String? lastEpisodeUrl,
    int? season,
    int? episode,
    String? episodeTitle,
    String? episodePosterUrl,
  }) async {
    final enabled = ref.read(generalSettingsProvider).watchHistoryEnabled;
    if (!enabled) return;

    // For livestreams, we don't save progress but we still want it in history
    final isLivestream = item.contentType == MultimediaContentType.livestream;
    final finalPosition = isLivestream ? 0 : position;
    final finalDuration = isLivestream ? 0 : duration;

    final repository = ref.read(historyRepositoryProvider);
    await repository.saveProgress(
      item,
      finalPosition,
      finalDuration,
      lastStreamUrl: lastStreamUrl,
      lastEpisodeUrl: lastEpisodeUrl,
      season: season,
      episode: episode,
      episodeTitle: episodeTitle,
      episodePosterUrl: episodePosterUrl,
    );
    refresh();
  }
}

/// One entry per title: watching the same show on two sources (AniKoto, then
/// Animenosub) kept two cards in Continue Watching. The most recently watched
/// one stays, in the list's own order.
List<HistoryItem> latestPerTitle(List<HistoryItem> history) {
  final newest = <String, HistoryItem>{};
  for (final h in history) {
    final key = historyTitleKey(h.item.title);
    final kept = newest[key];
    if (kept == null || h.timestamp > kept.timestamp) newest[key] = h;
  }
  return [
    for (final h in history)
      if (identical(newest[historyTitleKey(h.item.title)], h)) h,
  ];
}

/// A title as sources write it differently: case, punctuation and a trailing
/// year aside ("Love in Disguise (2026)" and "Love in Disguise" are one).
String historyTitleKey(String title) {
  final noYear = title.replaceAll(
    RegExp(r'\s*[(\[]\s*(19|20)\d\d\s*[)\]]\s*$'),
    '',
  );
  final key = noYear.toLowerCase().replaceAll(
    RegExp(r'[^\p{L}\p{N}]', unicode: true),
    '',
  );
  return key.isEmpty ? title : key;
}

/// Whether the show at [url] is caught up and [episode] is the one it was
/// caught up on.
bool caughtUpOn(List<HistoryItem> history, String url, Episode? episode) {
  if (episode == null) return false;
  for (final h in history) {
    if (h.item.url != url) continue;
    if (!h.caughtUp) return false;
    return h.lastEpisodeUrl == episode.url ||
        (episode.episode > 0 &&
            h.season == episode.season &&
            h.episode == episode.episode);
  }
  return false;
}
