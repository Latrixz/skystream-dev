import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/tmdb_config.dart';
import '../../../../core/network/dio_client_provider.dart';

/// A title's names in every language TMDB knows, for keeping a details page's
/// "Available Sources" to that title.
///
/// Sources search loosely: asked for "Spider-Man: Brand New Day", many sites
/// also answer with every other Spider-Man, and a Chinese site's answer is
/// 蜘蛛侠：崭新之日. Comparing each result with the title's names in all
/// languages (its translations and alternative titles) keeps the right one in
/// any language and drops the rest.
class TitleKey {
  final String mediaType; // 'movie' or 'tv'
  final int tmdbId;
  final String title;

  const TitleKey(this.mediaType, this.tmdbId, this.title);

  @override
  bool operator ==(Object other) =>
      other is TitleKey &&
      other.mediaType == mediaType &&
      other.tmdbId == tmdbId &&
      other.title == title;

  @override
  int get hashCode => Object.hash(mediaType, tmdbId, title);
}

/// The title's names, normalised ([normTitle]); empty when TMDB can't be
/// asked, which keeps every result (the section then works as before).
final titleNamesProvider = FutureProvider.family<Set<String>, TitleKey>((
  ref,
  key,
) async {
  final names = <String>{normTitle(key.title)};
  if (TmdbConfig.apiKey.isEmpty) return const {};
  try {
    final dio = ref.read(dioClientProvider);
    final res = await dio.get<Map<String, dynamic>>(
      '${TmdbConfig.baseUrl}/${key.mediaType}/${key.tmdbId}',
      queryParameters: {
        'api_key': TmdbConfig.apiKey,
        'append_to_response': 'translations,alternative_titles',
      },
    );
    final data = res.data;
    if (data == null) return const {};
    void add(Object? name) {
      if (name is String && name.trim().isNotEmpty) names.add(normTitle(name));
    }

    add(data['title']);
    add(data['name']);
    add(data['original_title']);
    add(data['original_name']);
    final translations =
        (data['translations'] as Map<String, dynamic>?)?['translations']
            as List<dynamic>?;
    for (final t in translations ?? const <dynamic>[]) {
      final d = (t as Map<String, dynamic>)['data'] as Map<String, dynamic>?;
      add(d?['title']);
      add(d?['name']);
    }
    final alt = data['alternative_titles'] as Map<String, dynamic>?;
    for (final a in [
      ...?(alt?['titles'] as List<dynamic>?),
      ...?(alt?['results'] as List<dynamic>?),
    ]) {
      add((a as Map<String, dynamic>)['title']);
    }
  } catch (_) {
    return const {};
  }
  names.removeWhere((n) => n.length < 2);
  return names;
});

/// Lowercase letters and digits only: "Spider-Man: Brand New Day" →
/// "spidermanbrandnewday", "蜘蛛侠：崭新之日" → "蜘蛛侠崭新之日".
String normTitle(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

/// What sites add to a title without making it another one: a year, a
/// language or cut ("普通话版", "粤语", "完整版"), and for a series a season.
final _extra = RegExp(
  r'(19|20)\d\d|普通话版?|國語版?|国语版?|粤语版?|粵語版?|台配版?|日语版?|英语版?|原声版?|中字|中文字幕|高清版?|完整版|未删减版?|导演剪辑版|加长版|dubbed|subbed|sub|dub|uncut|hd',
);
final _season = RegExp(
  r'第[一二三四五六七八九十\d]+[季部]|season\d+|s\d+|[一二三四五六七八九十\d]+',
);

/// Whether a source's result [name] is the title whose names are [names].
bool isSameTitle(String name, Set<String> names, {required bool series}) {
  if (names.isEmpty) return true;
  final n = normTitle(name);
  for (final t in names) {
    if (n == t) return true;
    if (!n.startsWith(t)) continue;
    var rest = n.substring(t.length).replaceAll(_extra, '');
    if (series) rest = rest.replaceAll(_season, '');
    if (rest.isEmpty) return true;
  }
  return false;
}
