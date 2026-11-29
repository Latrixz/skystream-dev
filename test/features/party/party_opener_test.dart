// Finding what a party plays on this device's own sources.
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/core/domain/entity/multimedia_item.dart';
import 'package:skystream/core/extensions/base_provider.dart';
import 'package:skystream/features/party/party_client.dart';
import 'package:skystream/features/party/party_code.dart';
import 'package:skystream/features/party/party_opener.dart';
import 'package:skystream/features/party/party_room.dart';

class _Source extends SkyStreamProvider {
  _Source(this.name, this.titles);
  @override
  final String name;
  final List<MultimediaItem> titles;
  int searched = 0;

  @override
  String get packageName => 'pkg.$name';
  @override
  Future<List<MultimediaItem>> search(
    String query, {
    CancelToken? cancelToken,
  }) async {
    searched++;
    return titles;
  }

  @override
  Future<MultimediaItem> getDetails(String url) async =>
      titles.firstWhere((t) => t.url == url);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

MultimediaItem _show(
  String url,
  int year, {
  int episodes = 3,
  int season = 1,
}) => MultimediaItem(
  title: 'Good Boy ($year)',
  url: url,
  posterUrl: '',
  year: year,
  contentType: MultimediaContentType.series,
  episodes: [
    for (var i = 1; i <= episodes; i++)
      Episode(name: 'E$i', url: '$url/$i', season: season, episode: i),
  ],
);

const _media = PartyMedia(
  title: 'Good Boy',
  source: 'Kisskh Asia',
  itemUrl: 'k/1',
  videoUrl: 'k/1/2',
  year: 2026,
  season: 1,
  episode: 2,
);

void main() {
  test('the same source comes first, and no other is asked', () async {
    final other = _Source('Other', [_show('o', 2026)]);
    final found = await findPartyMedia(_media, [
      other,
      _Source('Kisskh Asia', [_show('k/1', 2026)]),
    ]);
    expect(found!.url, 'k/1/2');
    expect(found.item.provider, 'pkg.Kisskh Asia');
    expect(other.searched, 0);
  });

  test('else the same title, year and episode on another', () async {
    final found = await findPartyMedia(_media, [
      _Source('Korean', [_show('kr', 2025)]),
      _Source('Short', [_show('s', 2026, episodes: 1)]),
      _Source('Mine', [_show('m', 2026)]),
    ]);
    expect(found!.url, 'm/2');
  });

  test('nowhere is said so', () async {
    expect(
      await findPartyMedia(_media, [
        _Source('Korean', [_show('kr', 2025)]),
      ]),
      isNull,
    );
    expect(await findPartyMedia(_media, []), isNull);
  });

  test('a source without seasons still matches, two seasons do not', () {
    final one = _show('x', 2026, season: 0).episodes!;
    expect(episodeFor(one, _media)!.url, 'x/2');
    final two = [...one, ..._show('y', 2026, season: 3).episodes!];
    expect(episodeFor(two, _media), isNull);
  });

  test('codes read as people type them', () {
    expect(partyCodeFrom(' abc-d2f '), 'ABCD2F');
    expect(partyCodeFrom(partyLink('ABCD2F')), 'ABCD2F');
    expect(PartyClient.defaultServer, startsWith('https://'));
    for (final bad in [null, '', 'ABC', 'ABCDE1', 'https://x.test/p#ABCD2F']) {
      expect(partyCodeFrom(bad), isNull, reason: '$bad');
    }
  });
}
