import 'package:dio/dio.dart';

import '../../../../core/domain/entity/multimedia_item.dart';
import '../../../../core/logger/app_logger.dart';

/// Posts one GraphQL query to AniList and returns the decoded `data` object,
/// or null when the request failed. Swapped out in tests.
typedef AniListQuery = Future<Map<String, dynamic>?> Function(
  String query,
  Map<String, dynamic> variables,
);

/// One AniList search result, as far as matching needs it.
class AniListCandidate {
  const AniListCandidate({
    required this.id,
    this.idMal,
    this.format,
    this.year,
    this.titles = const [],
  });

  final int id;
  final int? idMal;
  final String? format;
  final int? year;

  /// English, romaji and native titles plus synonyms.
  final List<String> titles;

  static AniListCandidate? fromJson(Map<String, dynamic> m) {
    final id = (m['id'] as num?)?.toInt();
    if (id == null) return null;
    final title = (m['title'] as Map?) ?? const {};
    return AniListCandidate(
      id: id,
      idMal: (m['idMal'] as num?)?.toInt(),
      format: m['format'] as String?,
      year:
          (m['seasonYear'] as num?)?.toInt() ??
          ((m['startDate'] as Map?)?['year'] as num?)?.toInt(),
      titles: [
        for (final t in [
          title['english'],
          title['romaji'],
          title['native'],
          ...?(m['synonyms'] as List?),
        ])
          if (t is String && t.trim().isNotEmpty) t,
      ],
    );
  }
}

/// Release markers sources put on the end of a title: `DUB`, `(Sub)`, `BD`,
/// `(English Dubbed)`. They name the copy, not the show.
final RegExp _trailingMarker = RegExp(
  r'[\s\-–:]*[(\[]?\s*(?:english\s+|eng\s+)?(?:dub|dubbed|sub|subbed|bd|uncensored)\s*[)\]]?\s*$',
  caseSensitive: false,
);

/// [title] without the release markers on its end.
String stripReleaseMarkers(String title) {
  var out = title.trim();
  while (true) {
    final next = out.replaceFirst(_trailingMarker, '').trim();
    if (next == out || next.isEmpty) return out;
    out = next;
  }
}

/// The form two titles are compared in: case, punctuation, apostrophes and
/// release markers gone, and `2nd Season` read as `Season 2`.
String normaliseAnimeTitle(String title) {
  var s = stripReleaseMarkers(title).toLowerCase();
  s = s.replaceAll(RegExp('[\'’‘`´]'), '').replaceAll('&', ' and ');
  s = s.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();
  s = s.replaceAllMapped(
    RegExp(r'\b(\d+)(?:st|nd|rd|th) season\b'),
    (m) => 'season ${m[1]}',
  );
  return s.replaceAll(RegExp(r'\s+'), ' ');
}

/// The one AniList entry [title] names, or null when no entry names it
/// exactly or more than one could be meant.
///
/// Conservative on purpose: what is picked here gets an irreversible write to
/// somebody's list. Only a title (or synonym) equal after normalising counts;
/// a known [year] must agree (exactly, or one year off when nothing agrees
/// exactly); and a tie that the format cannot break is no match at all.
AniListCandidate? pickAnimeMatch(
  String title,
  int? year,
  List<AniListCandidate> candidates, {
  bool isMovie = false,
}) {
  final wanted = normaliseAnimeTitle(title);
  if (wanted.isEmpty) return null;
  var pool = [
    for (final c in candidates)
      if (c.titles.any((t) => normaliseAnimeTitle(t) == wanted)) c,
  ];
  if (pool.isEmpty) return null;

  if (year != null) {
    final exact = [
      for (final c in pool)
        if (c.year == year) c,
    ];
    pool = exact.isNotEmpty
        ? exact
        : [
            for (final c in pool)
              if (c.year != null && (c.year! - year).abs() == 1) c,
          ];
    if (pool.isEmpty) return null;
  }
  if (pool.length == 1) return pool.single;

  final byFormat = [
    for (final c in pool)
      if ((c.format == 'MOVIE') == isMovie) c,
  ];
  return byFormat.length == 1 ? byFormat.single : null;
}

/// Finds a title's AniList and MyAnimeList ids through AniList's public API.
///
/// MAL and AniList can only be written to by their own ids, and most sources
/// report neither (or only MAL's). This fills the gaps the way CloudStream
/// does: an id one tracker knows maps exactly to the other's, and an anime
/// with no id at all is matched by its title. No sign-in is needed.
class AnimeIdLookup {
  AnimeIdLookup(Dio dio) : _query = _postTo(dio);

  AnimeIdLookup.withQuery(this._query);

  final AniListQuery _query;

  /// Successful answers only, keyed by what was asked. An empty map is a
  /// successful "no match", which is worth remembering too.
  final Map<String, Map<String, String>> _cache = {};

  static AniListQuery _postTo(Dio dio) => (query, variables) async {
    try {
      final response = await dio.post<dynamic>(
        'https://graphql.anilist.co',
        data: {'query': query, 'variables': variables},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      final body = response.data;
      if (body is! Map || body['data'] is! Map) return null;
      return Map<String, dynamic>.from(body['data'] as Map);
    } catch (e) {
      talker.error('AnimeIdLookup: AniList query failed', e);
      return null;
    }
  };

  static const String _byIdQuery = r'''
    query ($id: Int, $idMal: Int) {
      Media(id: $id, idMal: $idMal, type: ANIME) { id idMal }
    }
  ''';

  static const String _searchQuery = r'''
    query ($search: String) {
      Page(perPage: 15) {
        media(search: $search, type: ANIME) {
          id idMal format seasonYear startDate { year }
          title { english romaji native }
          synonyms
        }
      }
    }
  ''';

  /// The `mal`/`anilist` ids [known] lacks for [item], as far as they can be
  /// found. Returns only ids [known] does not already have, and null when
  /// AniList could not be asked (so a later retry may still find them).
  Future<Map<String, String>?> missingIds(
    MultimediaItem item,
    Map<String, String> known,
  ) async {
    final mal = int.tryParse(known['mal'] ?? '');
    final anilist = int.tryParse(known['anilist'] ?? '');
    if (mal != null && anilist != null) return const {};

    final Map<String, String>? found;
    if (mal != null || anilist != null) {
      found = await _cached(
        anilist != null ? 'anilist:$anilist' : 'mal:$mal',
        () => _byId(anilist: anilist, mal: mal),
      );
    } else if (item.contentType == MultimediaContentType.anime &&
        item.title.trim().isNotEmpty) {
      found = await _cached(
        'title:${normaliseAnimeTitle(item.title)}|${item.year}',
        () => _byTitle(item),
      );
    } else {
      return const {};
    }
    if (found == null) return null;
    return {
      for (final e in found.entries)
        if (int.tryParse(known[e.key] ?? '') == null) e.key: e.value,
    };
  }

  Future<Map<String, String>?> _cached(
    String key,
    Future<Map<String, String>?> Function() fetch,
  ) async {
    final hit = _cache[key];
    if (hit != null) return hit;
    final fetched = await fetch();
    if (fetched == null) return null;
    return _cache[key] = fetched;
  }

  static Map<String, String> _idsOf(int anilist, int? mal) => {
    'anilist': '$anilist',
    if (mal != null) 'mal': '$mal',
  };

  Future<Map<String, String>?> _byId({int? anilist, int? mal}) async {
    final data = await _query(_byIdQuery, {'id': ?anilist, 'idMal': ?mal});
    if (data == null) return null;
    final media = data['Media'];
    if (media is! Map) return const {};
    final id = (media['id'] as num?)?.toInt();
    if (id == null) return const {};
    return _idsOf(id, (media['idMal'] as num?)?.toInt());
  }

  Future<Map<String, String>?> _byTitle(MultimediaItem item) async {
    final data = await _query(_searchQuery, {
      'search': stripReleaseMarkers(item.title),
    });
    if (data == null) return null;
    final media = (data['Page'] as Map?)?['media'];
    final candidates = [
      for (final m in (media as List?) ?? const [])
        if (m is Map) ?AniListCandidate.fromJson(Map<String, dynamic>.from(m)),
    ];
    final match = pickAnimeMatch(item.title, item.year, candidates);
    talker.debug(
      'AnimeIdLookup: "${item.title}" (${item.year}) -> '
      '${match == null ? 'no unambiguous match' : 'AniList ${match.id}'}',
    );
    if (match == null) return const {};
    return _idsOf(match.id, match.idMal);
  }
}
