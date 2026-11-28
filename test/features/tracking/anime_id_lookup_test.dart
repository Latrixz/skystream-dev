/// AniList/MAL ids for anime that came without them: an exact MAL<->AniList
/// mapping, a conservative title match, and SyncManager handing the result to
/// the trackers (which could only ever address a title by those ids).
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/core/domain/entity/multimedia_item.dart';
import 'package:skystream/core/storage/secure_token_storage.dart';
import 'package:skystream/core/storage/storage_service.dart';
import 'package:skystream/features/tracking/data/anime_id_lookup.dart';
import 'package:skystream/features/tracking/data/simkl_service.dart';
import 'package:skystream/features/tracking/data/sync_manager.dart';
import 'package:skystream/features/tracking/data/sync_outbox.dart';
import 'package:skystream/features/tracking/data/tracking_service.dart';

/// AniList's answer for "Frieren: Beyond Journey's End", trimmed (2026-11).
const _frierenSearch = <Map<String, dynamic>>[
  {
    'id': 170068,
    'idMal': 56885,
    'format': 'ONA',
    'seasonYear': 2023,
    'title': {'english': null, 'romaji': 'Sousou no Frieren: ●● no Mahou'},
    'synonyms': ['Frieren: Beyond Journey’s End Mini Anime'],
  },
  {
    'id': 154587,
    'idMal': 52991,
    'format': 'TV',
    'seasonYear': 2023,
    'title': {
      'english': 'Frieren: Beyond Journey’s End',
      'romaji': 'Sousou no Frieren',
    },
    'synonyms': ['Frieren at the Funeral'],
  },
  {
    'id': 182255,
    'idMal': 59978,
    'format': 'TV',
    'seasonYear': 2026,
    'title': {
      'english': 'Frieren: Beyond Journey’s End Season 2',
      'romaji': 'Sousou no Frieren 2nd Season',
    },
    'synonyms': <String>[],
  },
];

List<AniListCandidate> get _candidates => [
  for (final m in _frierenSearch) AniListCandidate.fromJson(m)!,
];

MultimediaItem _anime(String title, {int? year, Map<String, String>? ids}) =>
    MultimediaItem(
      title: title,
      url: 'https://ext.test/${title.hashCode}',
      posterUrl: '',
      contentType: MultimediaContentType.anime,
      year: year,
      syncData: ids,
    );

/// An AniList that answers searches with [_frierenSearch] and id lookups
/// from a fixed table, counting the queries it was sent.
class _FakeAniList {
  int calls = 0;
  bool offline = false;

  Future<Map<String, dynamic>?> call(
    String query,
    Map<String, dynamic> variables,
  ) async {
    calls++;
    if (offline) return null;
    if (variables.containsKey('search')) {
      return {
        'Page': {'media': _frierenSearch},
      };
    }
    final byMal = {52991: 154587, 59978: 182255};
    final mal = variables['idMal'] as int?;
    final id = variables['id'] as int? ?? byMal[mal];
    if (id == null) return {'Media': null};
    final malOf = {for (final e in byMal.entries) e.value: e.key};
    return {
      'Media': {'id': id, 'idMal': malOf[id]},
    };
  }
}

class _NoTokens extends SecureTokenStorage {
  _NoTokens() : super(StorageService());

  @override
  Future<String?> read(String key) async => null;
}

class _LookupSimkl extends SimklService {
  _LookupSimkl(this.ids) : super(Dio(), _NoTokens());

  final Map<String, String> ids;

  @override
  Future<bool> get isLoggedIn async => false;

  @override
  Future<Map<String, String>> syncIds(MultimediaItem item) async => ids;
}

/// A signed-in tracker that records what it was asked to write.
class _Recording extends Fake implements TrackingService {
  _Recording(this.idPrefix);

  @override
  final String idPrefix;

  @override
  String get name => idPrefix;

  Map<String, String>? ids;
  int writes = 0;

  @override
  Future<bool> get isLoggedIn async => true;

  @override
  Future<bool> markWatched(
    MultimediaItem item,
    Episode? episode, {
    Map<String, String>? resolvedIds,
  }) async {
    writes++;
    ids = resolvedIds;
    return true;
  }
}

Episode _ep(int number, {int season = 1}) => Episode(
  name: 'Ep $number',
  url: 'e$number',
  season: season,
  episode: number,
);

void main() {
  group('normaliseAnimeTitle', () {
    test('ignores punctuation, curly quotes and release markers', () {
      final want = normaliseAnimeTitle("Frieren: Beyond Journey's End");
      expect(normaliseAnimeTitle('Frieren: Beyond Journey’s End DUB'), want);
      expect(normaliseAnimeTitle('Frieren - Beyond Journeys End (Sub)'), want);
      expect(normaliseAnimeTitle('Frieren: Beyond Journey’s End BD'), want);
      expect(
        normaliseAnimeTitle('Frieren: Beyond Journey’s End (English Dubbed)'),
        want,
      );
    });

    test('reads "2nd Season" as "Season 2"', () {
      expect(
        normaliseAnimeTitle('Sousou no Frieren 2nd Season'),
        normaliseAnimeTitle('Sousou no Frieren Season 2'),
      );
      expect(
        normaliseAnimeTitle('Solo Leveling Season 2 -Arise from the Shadow-'),
        normaliseAnimeTitle('Solo Leveling Season 2: Arise from the Shadow'),
      );
    });

    test('keeps a title that is nothing but a marker', () {
      expect(stripReleaseMarkers('Dub'), 'Dub');
    });
  });

  group('pickAnimeMatch', () {
    test('picks the entry the title names, not its spin-offs', () {
      expect(
        pickAnimeMatch(
          'Frieren: Beyond Journey’s End DUB',
          2023,
          _candidates,
        )?.id,
        154587,
      );
      expect(
        pickAnimeMatch(
          'Frieren: Beyond Journey’s End Season 2',
          2026,
          _candidates,
        )?.id,
        182255,
      );
      expect(
        pickAnimeMatch('Sousou no Frieren', null, _candidates)?.id,
        154587,
      );
    });

    test('no exact title, no match', () {
      expect(pickAnimeMatch('Frieren', 2023, _candidates), isNull);
      expect(pickAnimeMatch('', null, _candidates), isNull);
    });

    test('a known year must agree, give or take one', () {
      expect(pickAnimeMatch('Sousou no Frieren', 2015, _candidates), isNull);
      expect(
        pickAnimeMatch('Sousou no Frieren', 2024, _candidates)?.id,
        154587,
      );
    });

    test('a tie the format cannot break is no match', () {
      const a = AniListCandidate(
        id: 1,
        format: 'TV',
        year: 2020,
        titles: ['X'],
      );
      const b = AniListCandidate(
        id: 2,
        format: 'TV',
        year: 2020,
        titles: ['X'],
      );
      const movie = AniListCandidate(
        id: 3,
        format: 'MOVIE',
        year: 2020,
        titles: ['X'],
      );
      expect(pickAnimeMatch('X', 2020, [a, b]), isNull);
      expect(pickAnimeMatch('X', 2020, [a, movie])?.id, 1);
      expect(pickAnimeMatch('X', 2020, [a, movie], isMovie: true)?.id, 3);
    });
  });

  group('AnimeIdLookup', () {
    test('maps a MAL id to AniList exactly, without a title search', () async {
      final api = _FakeAniList();
      final lookup = AnimeIdLookup.withQuery(api.call);
      final ids = await lookup.missingIds(
        _anime('Whatever', ids: {'mal': '52991'}),
        {'mal': '52991'},
      );
      expect(ids, {'anilist': '154587'});
    });

    test('matches an id-less anime by title, and caches it', () async {
      final api = _FakeAniList();
      final lookup = AnimeIdLookup.withQuery(api.call);
      final item = _anime('Frieren: Beyond Journey’s End Season 2', year: 2026);
      expect(await lookup.missingIds(item, {}), {
        'anilist': '182255',
        'mal': '59978',
      });
      await lookup.missingIds(item, {});
      expect(api.calls, 1);
    });

    test('a failed request is not remembered as "no match"', () async {
      final api = _FakeAniList()..offline = true;
      final lookup = AnimeIdLookup.withQuery(api.call);
      final item = _anime('Sousou no Frieren', year: 2023);
      expect(await lookup.missingIds(item, {}), isNull);
      api.offline = false;
      expect(await lookup.missingIds(item, {}), {
        'anilist': '154587',
        'mal': '52991',
      });
    });

    test('only anime are matched by title', () async {
      final api = _FakeAniList();
      final lookup = AnimeIdLookup.withQuery(api.call);
      final film = MultimediaItem(
        title: 'Sousou no Frieren',
        url: 'u',
        posterUrl: '',
        contentType: MultimediaContentType.series,
      );
      expect(await lookup.missingIds(film, {}), isEmpty);
      expect(api.calls, 0);
    });
  });

  group('SyncManager', () {
    test('an anime with no ids at all reaches AniList and MAL', () async {
      final anilist = _Recording('anilist');
      final mal = _Recording('mal');
      final trakt = _Recording('trakt');
      final manager = SyncManager([
        anilist,
        mal,
        trakt,
      ], animeIds: AnimeIdLookup.withQuery(_FakeAniList().call));
      final result = await manager.dispatch(
        SyncOp.markWatched,
        _anime('Frieren: Beyond Journey’s End DUB', year: 2023),
        _ep(1),
        1.0,
        const {},
      );
      expect(anilist.ids?['anilist'], '154587');
      expect(mal.ids?['mal'], '52991');
      // Trakt has nothing to address an id-less title by: not owed, not
      // failed, so the outbox does not retry it.
      expect(trakt.writes, 0);
      expect(result.delivered, {'anilist', 'mal'});
      expect(result.failed, isEmpty);
    });

    test('AniList unreachable: the write stays owed, for a retry', () async {
      final anilist = _Recording('anilist');
      final manager = SyncManager(
        [anilist],
        animeIds: AnimeIdLookup.withQuery(
          (_FakeAniList()..offline = true).call,
        ),
      );
      final result = await manager.dispatch(
        SyncOp.markWatched,
        _anime('Sousou no Frieren', year: 2023),
        _ep(1),
        1.0,
        const {},
      );
      expect(anilist.writes, 0);
      expect(result.failed, {'anilist'});
    });

    test("a source's MAL id gets AniList's added", () async {
      final anilist = _Recording('anilist');
      final manager = SyncManager([
        anilist,
      ], animeIds: AnimeIdLookup.withQuery(_FakeAniList().call));
      await manager.dispatch(
        SyncOp.markWatched,
        _anime('Frieren', ids: {'mal': '59978'}),
        _ep(3),
        1.0,
        const {},
      );
      expect(anilist.ids, {'mal': '59978', 'anilist': '182255'});
    });

    test(
      "Simkl's series-level ids are not written a later season's episode",
      () async {
        final mal = _Recording('mal');
        final manager = SyncManager([
          _LookupSimkl({'simkl': '9', 'mal': '52991'}),
          mal,
        ]);
        final show = MultimediaItem(
          title: 'Frieren',
          url: 'https://ext.test/frieren',
          posterUrl: '',
          contentType: MultimediaContentType.series,
          tmdbId: 209867,
        );
        await manager.dispatch(
          SyncOp.markWatched,
          show,
          _ep(3, season: 2),
          1.0,
          const {},
        );
        expect(mal.writes, 0);
        await manager.dispatch(SyncOp.markWatched, show, _ep(3), 1.0, const {});
        expect(mal.ids?['mal'], '52991');
      },
    );
  });
}
