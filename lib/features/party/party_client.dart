import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'party_chat.dart';
import 'party_room.dart';

enum PartyLink { connecting, connected, lost, ended }

/// Why a party can't be joined, or is over.
enum PartyProblem { unknownRoom, full, over, replaced, offline }

/// The connection to one room: says what it is told to, keeps the room as the
/// server last told it and the two clocks' difference, and comes back by
/// itself after a dropped connection.
class PartyClient {
  PartyClient({
    required this.code,
    required this.name,
    this.avatar = 0,
    this.hostKey,
    this.server = defaultServer,
    String? secret,
    @visibleForTesting Future<WebSocket> Function(String url)? connect,
  }) : secret = secret ?? _random(24),
       _connect = connect ?? WebSocket.connect;

  static const String defaultServer = String.fromEnvironment(
    'PARTY_SERVER',
    defaultValue: 'https://skystream-party.airroom.workers.dev',
  );

  final String code;
  final String name;
  final int avatar;
  final String? hostKey;
  final String server;
  final Future<WebSocket> Function(String url) _connect;

  /// What proves this device is the same one after a dropped connection. The
  /// server shows others only a hash of it.
  final String secret;

  final ValueNotifier<PartyRoom?> room = ValueNotifier(null);
  final ValueNotifier<PartyLink> link = ValueNotifier(PartyLink.connecting);
  PartyProblem? problem;

  final _reactions = StreamController<(String, String)>.broadcast();

  final _chats = StreamController<PartyChat>.broadcast();

  /// Messages as they come.
  Stream<PartyChat> get chats => _chats.stream;

  /// The last messages, oldest first, those from before this device joined
  /// included.
  final ValueNotifier<List<PartyChat>> chatLog = ValueNotifier(const []);

  static const int _keepChats = 50;

  void _logged(Iterable<PartyChat> more) {
    final byN = {for (final c in chatLog.value) c.n: c};
    for (final c in more) {
      byN[c.n] = c;
    }
    final all = byN.values.toList()..sort((a, b) => a.n.compareTo(b.n));
    chatLog.value = all.length > _keepChats
        ? all.sublist(all.length - _keepChats)
        : all;
  }

  /// Who reacted, and with what.
  Stream<(String, String)> get reactions => _reactions.stream;

  WebSocket? _ws;
  Timer? _keepAlive;
  Timer? _retry;
  int _attempts = 0;
  DateTime? _lostAt;
  bool _closed = false;

  /// The server's clock less this device's, from the quickest answers.
  int _offset = 0;
  int _bestTrip = 1 << 30;

  int get serverNow => DateTime.now().millisecondsSinceEpoch + _offset;

  static String _random(int n) {
    const chars = 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    return List.generate(n, (_) => chars[r.nextInt(chars.length)]).join();
  }

  /// A new room: its code and the key that makes this device the host.
  static Future<(String, String)> create({
    String server = defaultServer,
    http.Client? client,
  }) async {
    final post = client?.post ?? http.post;
    final r = await post(Uri.parse('$server/v1/rooms'))
        .timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) throw HttpException('server ${r.statusCode}');
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    return (j['code'] as String, j['hostKey'] as String);
  }

  static Future<bool> exists(
    String code, {
    String server = defaultServer,
    http.Client? client,
  }) async {
    final get = client?.get ?? http.get;
    final r = await get(Uri.parse('$server/v1/rooms/$code'))
        .timeout(const Duration(seconds: 10));
    if (r.statusCode == 200) return true;
    if (r.statusCode == 404) return false;
    throw HttpException('server ${r.statusCode}');
  }

  Future<void> open() async {
    if (_closed) return;
    link.value = PartyLink.connecting;
    try {
      final ws = await _connect(
        '${server.replaceFirst('http', 'ws')}/v1/rooms/$code/ws',
      ).timeout(const Duration(seconds: 10));
      if (_closed) {
        unawaited(ws.close());
        return;
      }
      _ws = ws;
      ws.listen(_took, onDone: () => _dropped(ws), onError: (_) {});
      _say({
        't': 'hello',
        'secret': secret,
        'name': name,
        'avatar': avatar,
        'hostKey': ?hostKey,
      });
      for (var i = 0; i < 4; i++) {
        Timer(Duration(milliseconds: 250 * i), _ping);
      }
      _keepAlive?.cancel();
      var beats = 0;
      _keepAlive = Timer.periodic(const Duration(seconds: 15), (_) {
        // Answered without waking the room; the clock now and then.
        beats++ % 8 == 7 ? _ping() : _ws?.add('.');
      });
    } catch (_) {
      _again();
    }
  }

  void _ping() =>
      _say({'t': 'ping', 'c': DateTime.now().millisecondsSinceEpoch});

  void _took(dynamic data) {
    if (data is! String || data == '.') return;
    final Object? j;
    try {
      j = jsonDecode(data);
    } catch (_) {
      return;
    }
    if (j is! Map<String, dynamic>) return;
    switch (j['t']) {
      case 'room':
        final next = PartyRoom.fromJson(j);
        if (next == null) return;
        _attempts = 0;
        _lostAt = null;
        link.value = PartyLink.connected;
        room.value = next;
      case 'pong':
        final sent = j['c'];
        final at = j['s'];
        if (sent is! int || at is! int) return;
        final now = DateTime.now().millisecondsSinceEpoch;
        final trip = now - sent;
        // A slower answer says less; let an old quick one fade.
        if (trip <= _bestTrip + 5) {
          _bestTrip = trip;
          _offset = at - (sent + trip ~/ 2);
        } else {
          _bestTrip += 20;
        }
      case 'chat':
        final chat = PartyChat.fromJson(j);
        if (chat == null || chatLog.value.any((c) => c.n == chat.n)) return;
        _logged([chat]);
        _chats.add(chat);
      case 'chats':
        if (j['list'] case final List<dynamic> list) {
          _logged([for (final c in list) ?PartyChat.fromJson(c)]);
        }
      case 'react':
        if (j['from'] case final String from) {
          if (j['e'] case final String e) _reactions.add((from, e));
        }
    }
  }

  void _dropped(WebSocket ws) {
    if (_ws != ws) return;
    _ws = null;
    _keepAlive?.cancel();
    if (_closed) return;
    switch (ws.closeCode) {
      case 4001:
        _end(PartyProblem.full);
      case 4004:
        // Taken for gone while it wasn't heard: it is back.
        _again();
      case 4002:
        _end(PartyProblem.replaced);
      case 4003:
        _end(PartyProblem.over);
      default:
        _again();
    }
  }

  void _again() {
    if (_closed) return;
    _lostAt ??= DateTime.now();
    if (DateTime.now().difference(_lostAt!) > const Duration(minutes: 3)) {
      return _end(PartyProblem.offline);
    }
    link.value = PartyLink.lost;
    final wait = Duration(seconds: min(15, 1 << min(_attempts++, 4)));
    _retry?.cancel();
    _retry = Timer(wait, () async {
      // A room that is gone answers nothing a WebSocket can tell apart.
      try {
        if (!await exists(code, server: server)) {
          return _end(PartyProblem.over);
        }
      } catch (_) {}
      await open();
    });
  }

  void _end(PartyProblem why) {
    problem = why;
    _shut();
    link.value = PartyLink.ended;
  }

  void _say(Map<String, dynamic> msg) {
    try {
      _ws?.add(jsonEncode(msg));
    } catch (_) {}
  }

  void sendState({required double position, required bool playing}) => _say({
    't': 'state',
    'm': room.value?.m ?? 0,
    'pos': position,
    'playing': playing,
  });

  void sendMedia(PartyMedia media, {double position = 0, bool ready = false}) =>
      _say({
        't': 'media',
        'media': media.toJson(),
        'pos': position,
        'playing': true,
        'ready': ready,
      });

  void sendCut(PartyCut cut) => _say({
    't': 'cut',
    'm': room.value?.m ?? 0,
    'stream': cut.stream,
    'length': cut.length,
  });

  void sendReady() => _say({'t': 'ready', 'm': room.value?.m ?? 0});
  void sendWait() => _say({'t': 'wait', 'm': room.value?.m ?? 0});
  void sendAway(bool away) => _say({'t': 'away', 'on': away});
  void sendWatching(bool watching) => _say({'t': 'watching', 'on': watching});
  void sendEveryone(bool everyone) =>
      _say({'t': 'control', 'everyone': everyone});
  void sendChat(String text) => _say({'t': 'chat', 'x': text});
  void react(String emoji) => _say({'t': 'react', 'e': emoji});

  void _shut() {
    _closed = true;
    _retry?.cancel();
    _keepAlive?.cancel();
    final ws = _ws;
    _ws = null;
    unawaited(ws?.close());
  }

  /// Leaves the room for good.
  void leave() {
    if (_closed) return;
    _say({'t': 'bye'});
    _shut();
  }
}
