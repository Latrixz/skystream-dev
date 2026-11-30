/// A show whose newest episode has been watched stays in Continue Watching
/// while it may have more to come, and moves on when its next episode is out.
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:skystream/core/domain/entity/multimedia_item.dart';
import 'package:skystream/core/extensions/base_provider.dart';
import 'package:skystream/core/storage/history_repository.dart';
import 'package:skystream/core/storage/storage_service.dart';
import 'package:skystream/features/home/domain/new_episode_check.dart';
import 'package:skystream/features/library/presentation/history_provider.dart';
import 'package:skystream/features/player/domain/caught_up.dart';

Episode ep(int n, {DubStatus dub = DubStatus.none, DateTime? airedAt}) =>
    Episode(
      name: 'Episode $n',
      url: 'https://ex/${dub.name}$n',
      season: 1,
      episode: n,
      dubStatus: dub,
      airedAt: airedAt,
    );

MultimediaItem show(
  int episodes, {
  ShowStatus status = ShowStatus.ongoing,
  List<Episode>? list,
}) => MultimediaItem(
  title: 'Show',
  url: 'https://ex/show',
  posterUrl: 'p',
  provider: 'src',
  contentType: MultimediaContentType.series,
  status: status,
  episodes: list ?? [for (var n = 1; n <= episodes; n++) ep(n)],
);

class _Source implements SkyStreamProvider {
  _Source(this.details);
  Future<MultimediaItem> Function() details;
  int asked = 0;

  @override
  Future<MultimediaItem> getDetails(String url) {
    asked++;
    return details();
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnsupportedError('${i.memberName}');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('kept in history', () {
    late Directory dir;
    late HistoryRepository history;

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('caught_up');
      Hive.init(dir.path);
      final storage = StorageService();
      await storage.initHistory();
      history = HistoryRepository(storage);
    });
    tearDown(() async {
      await Hive.close();
      dir.deleteSync(recursive: true);
    });

    Future<HistoryItem> after(MultimediaItem item, int n, double at) async {
      await history.saveProgress(
        item,
        (3600000 * at).round(),
        3600000,
        lastEpisodeUrl: 'https://ex/none$n',
        season: 1,
        episode: n,
      );
      return history.getWatchHistory().single;
    }

    test('the newest episode finished is caught up, with its status', () async {
      final h = await after(show(3), 3, 0.95);
      expect(h.caughtUp, isTrue);
      expect(h.item.status, ShowStatus.ongoing);
      expect((await after(show(3, status: ShowStatus.unknown), 3, 0.95)).caughtUp, isTrue);
    });

    test('an earlier, unfinished or last-ever episode is not', () async {
      expect((await after(show(3), 2, 0.95)).caughtUp, isFalse);
      expect((await after(show(3), 3, 0.5)).caughtUp, isFalse);
      expect((await after(show(3, status: ShowStatus.completed), 3, 0.95)).caughtUp, isFalse);
    });

    test('watching the newest again takes the mark off', () async {
      expect((await after(show(3), 3, 0.95)).caughtUp, isTrue);
      expect((await after(show(3), 3, 0.2)).caughtUp, isFalse);
    });

    test('a new episode is marked until it is watched', () async {
      await after(show(4), 4, 0);
      await history.markNewEpisode('https://ex/show');
      expect(history.getWatchHistory().single.newEpisode, isTrue);
      expect((await after(show(4), 4, 0.1)).newEpisode, isFalse);
    });

    test('an entry from before the update reads as neither', () {
      final h = HistoryItem.fromMap({'title': 'T', 'url': 'u'});
      expect(h.caughtUp, isFalse);
      expect(h.newEpisode, isFalse);
      expect(h.item.status, ShowStatus.unknown);
    });
  });

  group('the next episode', () {
    Episode? out(MultimediaItem item, int n, {Set<int> seen = const {}, String? url}) =>
        episodeOutSince(
          item: item,
          episodeUrl: url ?? 'https://ex/none$n',
          season: 1,
          episode: n,
          isWatched: (e) => seen.contains(e.episode),
        );

    test('is the one after', () => expect(out(show(5), 3)!.episode, 4));
    test('is none yet', () => expect(out(show(3), 3), isNull));
    test('is the first not seen elsewhere', () {
      expect(out(show(6), 3, seen: {4, 5})!.episode, 6);
      expect(out(show(5), 3, seen: {4, 5}), isNull);
    });
    test('is found by number when the source changed its links', () {
      expect(out(show(5), 3, url: 'https://old/3')!.episode, 4);
    });
    test('is not one that has yet to air', () {
      final list = [ep(1), ep(2, airedAt: DateTime.now().add(const Duration(days: 3)))];
      expect(out(show(0, list: list), 1), isNull);
    });
    test('keeps to the dub being watched', () {
      final list = [
        for (var n = 1; n <= 3; n++) ...[
          ep(n, dub: DubStatus.subbed),
          if (n < 3) ep(n, dub: DubStatus.dubbed),
        ],
      ];
      final item = show(0, list: list);
      expect(out(item, 2, url: 'https://ex/dubbed2'), isNull);
      expect(out(item, 2, url: 'https://ex/subbed2')!.url, 'https://ex/subbed3');
    });
    test('is none when the watched one cannot be found', () {
      expect(out(show(3), 9, url: 'x'), isNull);
    });
  });

  group('asking the sources', () {
    late List<HistoryItem> history;
    late _Source source;
    late DateTime now;
    late List<(String, String)> moved;
    String? checks;

    HistoryItem entry({bool caughtUp = true}) => HistoryItem(
      item: MultimediaItem(
        title: 'My Show',
        url: 'https://ex/show',
        posterUrl: 'old',
        provider: 'saved-id',
        contentType: MultimediaContentType.series,
      ),
      position: 95,
      duration: 100,
      lastEpisodeUrl: 'https://ex/none3',
      season: 1,
      episode: 3,
      timestamp: 0,
      caughtUp: caughtUp,
    );

    NewEpisodeCheck check({bool installed = true}) => NewEpisodeCheck(
      history: () => history,
      provider: (_) => installed ? source : null,
      isWatched: (_, _) => false,
      moveOn: (item, next) async =>
          moved.add(('${item.title}|${item.provider}|${item.posterUrl}', next.url)),
      readChecks: () => checks,
      saveChecks: (v) async => checks = v,
      now: () => now,
    );

    setUp(() {
      history = [entry()];
      source = _Source(() async => show(4));
      now = DateTime(2026, 11, 30);
      moved = [];
      checks = null;
    });

    test('moves the show on, under its own name and source', () async {
      await check().run(busy: () => false);
      expect(moved, [('My Show|saved-id|p', 'https://ex/none4')]);
    });

    test('asks again only after six hours, also after a restart', () async {
      source.details = () async => show(3);
      await check().run(busy: () => false);
      now = now.add(const Duration(hours: 5));
      await check().run(busy: () => false);
      expect(source.asked, 1);
      now = now.add(const Duration(hours: 2));
      await check().run(busy: () => false);
      expect(source.asked, 2);
      expect(moved, isEmpty);
    });

    test('a source still loading does not use up the turn', () async {
      await check(installed: false).run(busy: () => false);
      await check().run(busy: () => false);
      expect(moved, hasLength(1));
    });

    test('leaves other shows alone, and waits while a video plays', () async {
      history = [entry(caughtUp: false)];
      await check().run(busy: () => false);
      history = [entry()];
      await check().run(busy: () => true);
      expect(source.asked, 0);
    });

    test('a show removed while its source answered stays removed', () async {
      source.details = () async {
        history = [];
        return show(4);
      };
      await check().run(busy: () => false);
      expect(moved, isEmpty);
    });

    test('a source that fails changes nothing', () async {
      source.details = () async => throw Exception('down');
      await check().run(busy: () => false);
      expect(moved, isEmpty);
    });

    test('a page opened while caught up is recognised', () {
      expect(caughtUpOn(history, 'https://ex/show', ep(3)), isTrue);
      expect(caughtUpOn(history, 'https://ex/show', ep(4)), isFalse);
      expect(caughtUpOn(history, 'https://ex/other', ep(3)), isFalse);
      expect(caughtUpOn([entry(caughtUp: false)], 'https://ex/show', ep(3)), isFalse);
    });
  });

  test('a show of unknown status leaves the row after a month', () {
    HistoryItem h(ShowStatus s, {bool caughtUp = true}) => HistoryItem(
      item: show(3, status: s),
      position: 95,
      duration: 100,
      timestamp: DateTime(2026, 10, 1).millisecondsSinceEpoch,
      caughtUp: caughtUp,
    );
    final later = DateTime(2026, 11, 5);
    expect(showsInContinueWatching(h(ShowStatus.unknown), later), isFalse);
    expect(showsInContinueWatching(h(ShowStatus.unknown), DateTime(2026, 10, 20)), isTrue);
    expect(showsInContinueWatching(h(ShowStatus.ongoing), later), isTrue);
    expect(showsInContinueWatching(h(ShowStatus.unknown, caughtUp: false), later), isTrue);
  });
}
