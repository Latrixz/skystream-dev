/// Whether a finished episode is the end of its show, or only the newest one
/// out so far.
///
/// Finishing the last listed episode used to take the show out of Continue
/// Watching, as if it had ended. A show that is still coming out, or that the
/// source doesn't say has ended, stays instead, marked as caught up.
library;

import '../../../core/domain/entity/multimedia_item.dart';
import 'episode_navigator.dart';
import 'playback_progress.dart' show kCompletedFraction;

/// The source says the show has ended and names no episode to come.
bool showHasEnded(MultimediaItem item) =>
    item.status == ShowStatus.completed && item.nextAiring == null;

/// Whether [position] of [duration] finishes the newest episode of a show that
/// hasn't ended.
bool isCaughtUp({
  required MultimediaItem item,
  required int position,
  required int duration,
  required String? episodeUrl,
  required int? season,
  required int? episode,
}) {
  if (duration <= 0 || position / duration < kCompletedFraction) return false;
  if (episodeUrl == null || showHasEnded(item)) return false;
  return nextEpisodeFor(
    item: item,
    current: Episode(
      name: '',
      url: episodeUrl,
      season: season ?? 0,
      episode: episode ?? 0,
    ),
    videoUrl: episodeUrl,
  ).isFinalEpisode;
}

/// The episode of [item] that has come out since the one at [episodeUrl] was
/// the newest, or null when there is none to watch yet.
Episode? episodeOutSince({
  required MultimediaItem item,
  required String? episodeUrl,
  required int? season,
  required int? episode,
  required bool Function(Episode) isWatched,
  DateTime? now,
}) {
  final at = now ?? DateTime.now();
  var current = _listed(item, episodeUrl, season, episode);
  // A list can hold hundreds of episodes, never a loop.
  for (var i = 0; current != null && i < 2000; i++) {
    final next = nextEpisodeFor(
      item: item,
      current: current,
      videoUrl: current.url,
    ).next;
    if (next == null) return null;
    final airs = next.airedAt ?? DateTime.tryParse(next.airDate ?? '');
    if (airs != null && airs.isAfter(at)) return null;
    if (!isWatched(next)) return next;
    current = next;
  }
  return null;
}

/// The episode as the list has it: its dub track decides what follows it.
Episode? _listed(
  MultimediaItem item,
  String? url,
  int? season,
  int? episode,
) {
  final episodes = item.episodes ?? const <Episode>[];
  for (final e in episodes) {
    if (e.url == url) return e;
  }
  if ((season ?? 0) <= 0 || (episode ?? 0) <= 0) return null;
  for (final e in episodes) {
    if (e.season == season && e.episode == episode) return e;
  }
  return null;
}
