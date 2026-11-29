import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/domain/entity/multimedia_item.dart';
import '../../core/extensions/base_provider.dart';
import '../../core/extensions/extension_manager.dart';
import '../../core/logger/app_logger.dart';
import '../../core/router/app_router.dart';
import '../../core/services/notification_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../details/presentation/playback_launcher.dart';
import 'party_room.dart';
import 'party_session.dart';

/// The title a party plays, found on one of this device's own sources.
typedef PartyFind = ({MultimediaItem item, String url, Episode? episode});

const Duration _perSource = Duration(seconds: 20);

/// Finds [media] here: on the same source, else by its title on another.
Future<PartyFind?> findPartyMedia(
  PartyMedia media,
  List<SkyStreamProvider> sources,
) async {
  final same = sources.firstWhereOrNull((p) => p.name == media.source);
  if (same != null) {
    try {
      final item = await same.getDetails(media.itemUrl).timeout(_perSource);
      final found = _in(item, media, same);
      if (found != null) return found;
    } catch (e) {
      talker.warning('Party: ${same.name} has no ${media.title}: $e');
    }
    // Its page may be down while its video isn't.
    return (
      item: MultimediaItem(
        title: media.title,
        url: media.itemUrl,
        posterUrl: media.poster ?? '',
        provider: same.packageName,
        year: media.year,
        contentType: media.movie
            ? MultimediaContentType.movie
            : MultimediaContentType.series,
      ),
      url: media.videoUrl,
      episode: media.movie
          ? null
          : Episode(
              name: media.episodeName ?? '',
              url: media.videoUrl,
              season: media.season ?? 1,
              episode: media.episode ?? 1,
            ),
    );
  }
  final done = Completer<PartyFind?>();
  final queue = [...sources.where((p) => p.hasSearch)];
  Future<void> worker() async {
    while (queue.isNotEmpty && !done.isCompleted) {
      final found = await _on(queue.removeAt(0), media);
      if (found != null && !done.isCompleted) done.complete(found);
    }
  }

  unawaited(
    Future.wait([for (var i = 0; i < 5; i++) worker()]).then((_) {
      if (!done.isCompleted) done.complete(null);
    }),
  );
  return done.future.timeout(
    const Duration(seconds: 40),
    onTimeout: () => null,
  );
}

Future<PartyFind?> _on(SkyStreamProvider source, PartyMedia media) async {
  try {
    final want = normalTitle(media.title);
    final hits = await source.search(media.title).timeout(_perSource);
    for (final hit in hits.where((h) => normalTitle(h.title) == want).take(2)) {
      final item = await source.getDetails(hit.url).timeout(_perSource);
      final year = item.year;
      // Shows share names; a year tells them apart.
      if (year != null && media.year != null && year != media.year) continue;
      final found = _in(item, media, source);
      if (found != null) return found;
    }
  } catch (_) {}
  return null;
}

PartyFind? _in(
  MultimediaItem details,
  PartyMedia media,
  SkyStreamProvider source,
) {
  final item = details.copyWith(provider: source.packageName);
  final episodes = item.episodes ?? const <Episode>[];
  if (media.movie) {
    final url = episodes.length == 1 ? episodes.first.url : item.url;
    return episodes.length > 1 ? null : (item: item, url: url, episode: null);
  }
  final episode =
      episodes.firstWhereOrNull((e) => e.url == media.videoUrl) ??
      episodeFor(episodes, media);
  return episode == null
      ? null
      : (item: item, url: episode.url, episode: episode);
}

/// The episode of [media] among [episodes], by its numbers.
Episode? episodeFor(List<Episode> episodes, PartyMedia media) {
  final number = media.episode;
  if (number == null) return null;
  final season = media.season ?? 1;
  final exact = episodes.firstWhereOrNull(
    (e) => e.episode == number && e.season == season,
  );
  if (exact != null) return exact;
  // Sources without seasons number them all the same.
  final sameNumber = episodes.where((e) => e.episode == number).toList();
  return sameNumber.length == 1 ? sameNumber.single : null;
}

/// Opens what the party plays, in place of whatever player is up.
Future<void> openPartyMedia(WidgetRef ref, PartyMedia media) async {
  final manager = ref.read(extensionManagerProvider.notifier);
  final launcher = ref.read(playbackLauncherProvider);
  final notices = ref.read(notificationServiceProvider);
  final context = rootNavigatorKey.currentContext;
  if (context == null) return;
  final l10n = AppLocalizations.of(context)!;
  final session = PartySession.instance;
  session.looking(media);
  final PartyFind? found;
  try {
    found = await findPartyMedia(media, manager.getAllProviders());
  } finally {
    if (session.finding == media.key) session.looking(null);
  }
  // Moved on, or left, meanwhile.
  if (PartySession.instance.room?.media?.key != media.key) return;
  if (found == null) {
    session.notFound(media);
    notices.showError(
      l10n.partyNotFound(media.label, media.source),
      title: l10n.party,
      icon: Icons.group_off_rounded,
    );
    return;
  }
  final top = rootNavigatorKey.currentContext;
  if (top == null || !top.mounted) return;
  final router = ref.read(appRouterProvider);
  if (playerRouteIsOnTop(router)) {
    router.pop();
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }
  final at = rootNavigatorKey.currentContext;
  if (at == null || !at.mounted) return;
  PartySession.instance.openedFor(media, found.episode?.url ?? found.url);
  await launcher.playInApp(
    at,
    item: found.item,
    videoUrl: found.url,
    episode: found.episode,
  );
}
