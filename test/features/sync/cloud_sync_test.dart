import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skystream/features/sync/cloud_sync.dart';

/// The sync server's rules (sync-worker/worker.js), in memory.
class _FakeServer {
  final spaces = <String, int>{};
  final entries = <String, Map<String, Map<String, dynamic>>>{};
  final pins = <String, String?>{};
  final deviceIds = <String>{};

  http.Client client() => MockClient((req) async {
    final code = (req.headers['authorization'] ?? '').replaceFirst(
      'Bearer ',
      '',
    );
    final path = req.url.path;
    final id = req.headers['x-device-id'];
    if (id != null && path != '/v1/spaces') deviceIds.add(id);
    Map<String, dynamic>? out;
    var status = 200;
    if (path == '/v1/spaces') {
      spaces.putIfAbsent(code, () => 0);
      entries.putIfAbsent(code, () => {});
      out = {'ok': true};
    } else if (path == '/v1/push' || path == '/v1/changes') {
      if (!spaces.containsKey(code)) {
        return http.Response('{"error":"unknown code"}', 404);
      }
      if (path == '/v1/push') {
        final seq = spaces[code] = spaces[code]! + 1;
        final list = (jsonDecode(req.body)['entries'] as List)
            .cast<Map<String, dynamic>>();
        for (final e in list) {
          if (!const {'h', 'b', 'p', 'k'}.contains(e['kind'])) continue;
          final id = '${e['kind']}|${e['key']}';
          final have = entries[code]![id];
          if (have != null &&
              (have['updatedAt'] as int) >= (e['updatedAt'] as int)) {
            continue;
          }
          entries[code]![id] = {...e, 'seq': seq};
        }
        out = {'ok': true};
      } else {
        final since = int.parse(req.url.queryParameters['since'] ?? '0');
        out = {
          'seq': spaces[code],
          'entries': entries[code]!.values
              .where((e) => (e['seq'] as int) > since)
              .toList(),
        };
      }
    } else if (path == '/v1/pair' && req.method == 'POST') {
      pins['123456'] = null;
      out = {'pin': '123456'};
    } else if (path.startsWith('/v1/pair/')) {
      final pin = path.split('/').last;
      if (!pins.containsKey(pin)) return http.Response('{}', 404);
      if (req.method == 'POST') {
        pins[pin] = code;
        out = {'ok': true};
      } else if (pins[pin] == null) {
        out = {'waiting': true};
      } else {
        out = {'code': pins.remove(pin)};
      }
    } else {
      status = 404;
    }
    return http.Response(jsonEncode(out ?? {}), status);
  });
}

class _Device {
  _Device(this.name);
  final String name;
  late Box<dynamic> history, library, meta, profiles, settings;
  final sync = CloudSync.forTest();
  var historyChanged = 0;

  Future<void> open(_FakeServer server) async {
    history = await Hive.openBox<dynamic>('${name}_h_main');
    library = await Hive.openBox<dynamic>('${name}_b_main');
    meta = await Hive.openBox<dynamic>('${name}_meta');
    profiles = await Hive.openBox<dynamic>('${name}_profiles');
    settings = await Hive.openBox<dynamic>('${name}_settings');
    sync.client = server.client();
    await sync.attach(
      history: history,
      library: library,
      meta: meta,
      onHistoryChanged: () => historyChanged++,
      timers: false,
      profiles: profiles,
      settings: settings,
      boxNameFor: (kind, profile) => '${name}_${kind}_$profile',
    );
  }
}

Future<void> _settle() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  test('a dead connection is tried again on a new one, once', () async {
    var made = 0;
    final client = RetryOnceClient(() {
      made++;
      return MockClient((req) async {
        if (made == 1) throw http.ClientException('Connection reset by peer');
        return http.Response(req.body, 200);
      });
    });
    final r = await client.post(Uri.parse('https://x.test/'), body: 'kept');
    expect((r.statusCode, r.body, made), (200, 'kept', 2));
    var tries = 0;
    final dead = RetryOnceClient(
      () => MockClient((_) async {
        tries++;
        throw http.ClientException(
          "SocketException: Failed host lookup: 'x.test' (OS Error: 7)",
        );
      }),
    );
    await expectLater(
      dead.get(Uri.parse('https://x.test/')),
      throwsA(isA<http.ClientException>()),
    );
    expect(tries, 2);
    expect(
      syncErrorText(
        http.ClientException(
          "SocketException: Failed host lookup: 'x.test' (OS Error: 7)",
        ),
      ),
      contains('DNS'),
    );
  });

  late Directory dir;
  late _FakeServer server;
  late _Device phone, tv;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('sync_test');
    Hive.init(dir.path);
    server = _FakeServer();
    phone = _Device('phone');
    tv = _Device('tv');
    await phone.open(server);
    await tv.open(server);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test(
    'a code joins devices, and history and bookmarks go both ways',
    () async {
      await phone.history.put('show-1', {
        'title': 'Show',
        'position': 100,
        'timestamp': 1000,
      });
      await phone.library.put('show-2', {'title': 'Saved'});
      await phone.sync.create();
      final code = phone.sync.code!;

      expect(await tv.sync.join('nope'), isFalse);
      expect(await tv.sync.join(CloudSync.pretty(code).toLowerCase()), isTrue);
      expect(tv.history.get('show-1')['position'], 100);
      expect(tv.library.get('show-2')['title'], 'Saved');
      expect(tv.historyChanged, greaterThan(0));

      // Watched further on the TV: the phone picks it up.
      await tv.history.put('show-1', {
        'title': 'Show',
        'position': 900,
        'timestamp': 5000,
      });
      await _settle();
      await tv.sync.sync();
      await phone.sync.sync();
      expect(phone.history.get('show-1')['position'], 900);

      // Removed on the phone: gone on the TV too.
      await phone.library.delete('show-2');
      await _settle();
      await phone.sync.sync();
      await tv.sync.sync();
      expect(tv.library.containsKey('show-2'), isFalse);
    },
  );

  test('writes that came from another device are not sent back', () async {
    await phone.sync.create();
    expect(await tv.sync.join(phone.sync.code!), isTrue);
    await phone.history.put('a', {'title': 'A', 'timestamp': 1});
    await _settle();
    await phone.sync.sync();
    await tv.sync.sync();
    await _settle();
    expect(tv.history.get('a')['title'], 'A');
    final before = server.spaces[phone.sync.code!];
    await tv.sync.sync();
    // The TV's sync pushes nothing new (an empty push still counts one).
    expect(
      server.entries[phone.sync.code!]!['h|a']!['seq'],
      lessThanOrEqualTo(before!),
    );
  });

  test('each device says who it is, so the others can list it', () async {
    await phone.sync.create();
    expect(await tv.sync.join(phone.sync.code!), isTrue);
    expect(server.deviceIds, {phone.sync.deviceId, tv.sync.deviceId});
    expect(phone.sync.deviceId, isNot(tv.sync.deviceId));
  });

  test("a profile and its own history reach the other device", () async {
    await phone.sync.create();
    expect(await tv.sync.join(phone.sync.code!), isTrue);
    await phone.profiles.put('kid1', {
      'id': 'kid1',
      'name': 'Kid',
      'avatar': 3,
      'updatedAt': 10,
    });
    // The kid's history lives in the kid's own box; sync sends it tagged.
    final kidHistory = await Hive.openBox<dynamic>('phone_h_kid1');
    await kidHistory.put('cartoon', {'title': 'Cartoon', 'timestamp': 20});
    await phone.sync.attach(
      history: kidHistory,
      library: await Hive.openBox<dynamic>('phone_b_kid1'),
      meta: phone.meta,
      onHistoryChanged: () {},
      timers: false,
      profiles: phone.profiles,
      activeProfile: 'kid1',
      boxNameFor: (kind, profile) => 'phone_${kind}_$profile',
    );
    await phone.sync.stop();
    await phone.sync.join(server.spaces.keys.first);
    await tv.sync.sync();
    expect(tv.profiles.get('kid1')['name'], 'Kid');
    final tvKid = await Hive.openBox<dynamic>('tv_h_kid1');
    expect(tvKid.get('cartoon')['title'], 'Cartoon');
    // The TV's own (first profile) history didn't get the kid's entry.
    expect(tv.history.containsKey('cartoon'), isFalse);
  });

  test(
    'API keys reach the other device, and the server only sees scrambled bytes',
    () async {
      await phone.settings.put('tmdb_api_key', 'my-tmdb-key-123');
      await phone.settings.put('some_other_setting', 'stays here');
      await phone.sync.create();
      expect(await tv.sync.join(phone.sync.code!), isTrue);
      expect(tv.settings.get('tmdb_api_key'), 'my-tmdb-key-123');
      expect(tv.settings.containsKey('some_other_setting'), isFalse);
      final stored = server.entries[phone.sync.code!]!['k|tmdb_api_key']!;
      expect(jsonEncode(stored), isNot(contains('my-tmdb-key-123')));
    },
  );

  test('a sealed key only opens with the same sync code', () {
    final sealed = CloudSync.seal('AAAABBBBCCCCDDDDEEEE', 'secret');
    expect(CloudSync.open('AAAABBBBCCCCDDDDEEEE', sealed), 'secret');
    expect(CloudSync.open('ZZZZBBBBCCCCDDDDEEEE', sealed), isNull);
  });

  test(
    'a device that ran a build before profiles catches up when it updates',
    () async {
      await phone.sync.create();
      expect(await tv.sync.join(phone.sync.code!), isTrue);
      // The phone renames the first profile and a second profile watches something.
      await phone.profiles.put('main', {
        'id': 'main',
        'name': 'Mark',
        'avatar': 4,
        'updatedAt': 50,
      });
      final kid = await Hive.openBox<dynamic>('phone_h_kid1');
      await phone.profiles.put('kid1', {
        'id': 'kid1',
        'name': 'Kid',
        'avatar': 1,
        'updatedAt': 60,
      });
      await kid.put('cartoon', {'title': 'Cartoon', 'timestamp': 70});
      await _settle();
      await phone.sync.stop();
      await phone.sync.join(server.spaces.keys.first);
      // What the old TV build did: moved its cursor past everything, kept no
      // profiles, and filed the kid's entry into the first profile's history.
      await tv.meta.put('cursor', server.spaces[phone.sync.code!]);
      await tv.meta.delete('schema');
      await tv.history.put('@kid1/cartoon', {
        'title': 'Cartoon',
        'timestamp': 70,
      });
      await _settle();
      // The new build starts.
      await tv.sync.attach(
        history: tv.history,
        library: tv.library,
        meta: tv.meta,
        onHistoryChanged: () {},
        timers: false,
        profiles: tv.profiles,
        settings: tv.settings,
        boxNameFor: (kind, profile) => 'tv_${kind}_$profile',
      );
      await tv.sync.sync();
      expect(tv.profiles.get('main')['name'], 'Mark');
      expect(tv.profiles.get('kid1')['name'], 'Kid');
      expect(tv.history.containsKey('@kid1/cartoon'), isFalse);
      // The kid's real entry is untouched on the server.
      expect(
        server.entries[phone.sync.code!]!['h|@kid1/cartoon']!['deleted'],
        isNot(true),
      );
    },
  );

  test('a TV joins by PIN without typing the code', () async {
    await phone.sync.create();
    final pin = await tv.sync.requestPin();
    expect(await tv.sync.checkPin(pin), isFalse);
    expect(await phone.sync.approvePin(pin), isTrue);
    expect(await tv.sync.checkPin(pin), isTrue);
    expect(tv.sync.code, phone.sync.code);
  });

  test('codes are 20 characters without look-alike letters', () {
    final c = CloudSync.newCode();
    expect(c, matches(RegExp(r'^[A-HJ-NP-Z2-9]{20}$')));
    expect(CloudSync.normalise(CloudSync.pretty(c).toLowerCase()), c);
  });
}
