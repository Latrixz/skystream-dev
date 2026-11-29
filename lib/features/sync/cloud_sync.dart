import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:pointycastle/export.dart' as pc;

import '../../core/storage/storage_service.dart';
import '../../core/config/tmdb_config.dart';
import '../profiles/profiles.dart';

/// Continue Watching and bookmarks, kept in step across a person's devices.
///
/// Devices that share a sync code share a space on the sync server
/// (sync-worker/ in this repo). Each history or bookmark entry is synced on
/// its own, newest change winning; deletions travel as tombstones. The code is
/// the only credential, so it is shown only on the device's own Sync screen.
class CloudSync {
  CloudSync._();
  static final CloudSync instance = CloudSync._();

  /// A separate instance, for tests that play two devices.
  @visibleForTesting
  CloudSync.forTest();

  static const String server = 'https://skystream-sync.airroom.workers.dev';
  static const String _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const Duration _debounce = Duration(seconds: 3);

  /// How often an open app asks for other devices' changes. Paused in the
  /// background.
  static const Duration _every = Duration(seconds: 10);

  /// Bumped after changes from other devices were written locally.
  final ValueNotifier<int> remoteChanges = ValueNotifier<int>(0);

  /// Bumped when API keys arrived from another device.
  final ValueNotifier<int> keysArrived = ValueNotifier<int>(0);

  /// Bumped when the code, last sync or error changed (for the Sync screen).
  final ValueNotifier<int> status = ValueNotifier<int>(0);

  Box<dynamic>? _history;
  Box<dynamic>? _library;
  VoidCallback _onHistoryChanged = () {};
  Box<dynamic>? _meta;
  final List<StreamSubscription<BoxEvent>> _subs = [];
  final Set<String> _suppress = {};
  Timer? _debounceTimer;
  Timer? _periodic;
  AppLifecycleListener? _lifecycle;
  bool _running = false;
  bool _again = false;
  http.Client _client = RetryOnceClient();

  String? get code => _meta?.get('code') as String?;
  bool get enabled => code != null;
  DateTime? get lastSync {
    final ms = _meta?.get('lastSync') as int?;
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  String? lastError;

  /// This device, as the others list it.
  String get deviceId {
    var id = _meta?.get('deviceId') as String?;
    if (id == null) {
      id = List.generate(
        16,
        (_) => _alphabet[Random.secure().nextInt(_alphabet.length)],
      ).join();
      _meta?.put('deviceId', id);
    }
    return id;
  }

  String deviceName = 'Device';

  static Future<String> _nameOfThisDevice() async {
    final info = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        final a = await info.androidInfo;
        final tv =
            a.systemFeatures.contains('android.software.leanback') ||
            a.systemFeatures.contains('android.hardware.type.television');
        final model = '${a.manufacturer} ${a.model}'.trim();
        return '${tv ? 'Android TV' : 'Android'} · $model';
      }
      if (Platform.isMacOS)
        return 'Mac · ${(await info.macOsInfo).computerName}';
      if (Platform.isWindows) {
        return 'Windows · ${(await info.windowsInfo).computerName}';
      }
      if (Platform.isIOS) return 'iPhone · ${(await info.iosInfo).name}';
      if (Platform.isLinux)
        return 'Linux · ${(await info.linuxInfo).prettyName}';
    } catch (_) {}
    return 'Device';
  }

  @visibleForTesting
  set client(http.Client c) => _client = c;

  Box<dynamic> _box(String kind) => kind == 'h' ? _history! : _library!;

  // --- Profiles: each profile's entries are keyed "@<profile>/<key>"; the
  // first profile's keep their plain keys, as before profiles existed. ---
  Box<dynamic>? _profiles;

  /// The settings box, for the API keys people type in (kind 'k'). Synced
  /// encrypted with a key made from the sync code, which the server never
  /// sees: it stores only scrambled bytes. Passwords and tracker logins stay
  /// on each device.
  Box<dynamic>? _settings;
  VoidCallback _onKeysChanged = () {};
  static const Set<String> syncedKeys = {
    'tmdb_api_key',
    'player_os_key',
    'player_subdl_key',
    'player_ss_key',
  };
  String _active = Profiles.mainId;
  String Function(String kind, String profile)? _boxNameFor;
  final Map<String, Box<dynamic>> _otherBoxes = {};

  static String _prefix(String profile) =>
      profile == Profiles.mainId ? '' : '@$profile/';

  static (String, String) _split(String syncKey) {
    if (!syncKey.startsWith('@')) return (Profiles.mainId, syncKey);
    final cut = syncKey.indexOf('/');
    if (cut < 0) return (Profiles.mainId, syncKey);
    return (syncKey.substring(1, cut), syncKey.substring(cut + 1));
  }

  /// The box and key an entry lives in on this device, or null when this
  /// device doesn't keep that kind (tests without profiles).
  Future<(Box<dynamic>, String)?> _target(String kind, String syncKey) async {
    if (kind == 'p') return _profiles == null ? null : (_profiles!, syncKey);
    if (kind == 'k') {
      if (_settings == null || !syncedKeys.contains(syncKey)) return null;
      return (_settings!, syncKey);
    }
    final (profile, key) = _split(syncKey);
    if (profile == _active) return (_box(kind), key);
    final nameFor = _boxNameFor;
    if (nameFor == null) return null;
    final name = nameFor(kind, profile);
    final box = _otherBoxes[name] ??= await Hive.openBox<dynamic>(name);
    return (box, key);
  }

  /// After storage is open. Safe to call again (a restarted app tree).
  Future<void> start(StorageService storage) => attach(
    history: storage.historyBoxForSync,
    library: storage.libraryBoxForSync,
    meta: null,
    onHistoryChanged: storage.markHistoryChanged,
    profiles: Profiles.listBox,
    settings: storage.settingsBoxForSync,
    onKeysChanged: () {
      TmdbConfig.setUserApiKey(storage.getString('tmdb_api_key'));
    },
    activeProfile: Profiles.activeId,
    boxNameFor: (kind, profile) => kind == 'h'
        ? Profiles.historyBoxOf(profile)
        : Profiles.libraryBoxOf(profile),
  );

  /// [start] with the boxes given directly (tests pass their own).
  Future<void> attach({
    required Box<dynamic> history,
    required Box<dynamic> library,
    required Box<dynamic>? meta,
    required VoidCallback onHistoryChanged,
    bool timers = true,
    Box<dynamic>? profiles,
    Box<dynamic>? settings,
    VoidCallback? onKeysChanged,
    String activeProfile = Profiles.mainId,
    String Function(String kind, String profile)? boxNameFor,
  }) async {
    _history = history;
    _library = library;
    _profiles = profiles;
    _settings = settings;
    _onKeysChanged = onKeysChanged ?? () {};
    _active = activeProfile;
    _boxNameFor = boxNameFor;
    _onHistoryChanged = onHistoryChanged;
    _meta ??= meta ?? await Hive.openBox<dynamic>('sync_box');
    if (timers) deviceName = await _nameOfThisDevice();
    for (final s in _subs) {
      await s.cancel();
    }
    _subs
      ..clear()
      ..add(_box('h').watch().listen((e) => _onLocal('h', e)))
      ..add(_box('b').watch().listen((e) => _onLocal('b', e)));
    if (_profiles != null) {
      _subs.add(_profiles!.watch().listen((e) => _onLocal('p', e)));
    }
    if (_settings != null) {
      _subs.add(
        _settings!
            .watch()
            .where((e) => syncedKeys.contains(e.key))
            .listen((e) => _onLocal('k', e)),
      );
    }
    // Profiles and keys sent before the server took them went nowhere: send
    // them once more.
    if (enabled && _meta!.get('schema') != 2) {
      final again = <String>{
        for (final k in _profiles?.keys ?? const <dynamic>[]) 'p|$k',
        for (final k in syncedKeys)
          if (_settings?.containsKey(k) ?? false) 'k|$k',
      };
      for (final id in again) {
        if (_meta!.get('u|$id') == null) await _meta!.put('u|$id', 1);
      }
      _addPending(again);
    }
    // Builds before profiles skipped profile entries but still moved past
    // them, and filed other profiles' entries ("@<profile>/...") into the
    // first profile's boxes. Once: take everything again (newest still wins)
    // and quietly drop those strays here, without telling the server.
    if (enabled && (_meta!.get('schema') as int? ?? 0) < 3) {
      await _meta!.put('cursor', 0);
      final nameFor = _boxNameFor;
      for (final kind in const ['h', 'b']) {
        final box = _active == Profiles.mainId
            ? _box(kind)
            : nameFor == null
            ? null
            : await Hive.openBox<dynamic>(nameFor(kind, Profiles.mainId));
        if (box == null) continue;
        final strays = box.keys.where((k) => '$k'.startsWith('@')).toList();
        for (final k in strays) {
          final id = '$kind|$k';
          if (_active == Profiles.mainId) _suppress.add(id);
          await box.delete(k);
          // Not ours to send: the entry belongs to that profile.
          await _meta!.delete('u|$id');
          await _meta!.put('pending', (_pending..remove(id)).toList());
        }
      }
    }
    await _meta!.put('schema', 3);
    if (!timers) return;
    _lifecycle ??= AppLifecycleListener(
      onHide: _background,
      onPause: _background,
      onShow: _foreground,
      onResume: _foreground,
    );
    _startPolling();
    if (enabled) unawaited(sync());
  }

  void _startPolling() {
    _periodic?.cancel();
    _periodic = Timer.periodic(_every, (_) {
      if (enabled) unawaited(sync());
    });
  }

  void _background() {
    _periodic?.cancel();
    _periodic = null;
    flushSoon();
  }

  void _foreground() {
    if (_periodic != null) return;
    _startPolling();
    if (enabled) unawaited(sync());
  }

  void _onLocal(String kind, BoxEvent e) {
    final id = kind == 'p' || kind == 'k'
        ? '$kind|${e.key}'
        : '$kind|${_prefix(_active)}${e.key}';
    if (_suppress.remove(id)) return;
    if (!enabled) return;
    _meta!.put('u|$id', DateTime.now().millisecondsSinceEpoch);
    _addPending({id});
    _debounceTimer?.cancel();
    _debounceTimer = Timer(_debounce, () => unawaited(sync()));
  }

  Set<String> get _pending =>
      ((_meta?.get('pending') as List?) ?? const []).cast<String>().toSet();

  void _addPending(Set<String> ids) =>
      _meta!.put('pending', {..._pending, ...ids}.toList());

  /// Sync soon, e.g. when the app goes to the background.
  void flushSoon() {
    if (!enabled) return;
    _debounceTimer?.cancel();
    unawaited(sync());
  }

  static String newCode() {
    final r = Random.secure();
    return List.generate(
      20,
      (_) => _alphabet[r.nextInt(_alphabet.length)],
    ).join();
  }

  static String normalise(String code) =>
      code.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  /// "ABCD-EFGH-JKLM-NPQR-STUV".
  static String pretty(String code) => [
    for (var i = 0; i < code.length; i += 4)
      code.substring(i, min(i + 4, code.length)),
  ].join('-');

  Map<String, String> _auth(String code) => {
    'authorization': 'Bearer $code',
    'content-type': 'application/json',
    'x-device-id': deviceId,
    'x-device-name': Uri.encodeComponent(deviceName),
  };

  /// Starts a new sync for this device's history and bookmarks.
  Future<void> create() async {
    final c = newCode();
    final r = await _client.post(
      Uri.parse('$server/v1/spaces'),
      headers: _auth(c),
    );
    if (r.statusCode != 200) throw SyncException('server ${r.statusCode}');
    await _enable(c);
  }

  /// Joins the devices that use [rawCode]. Returns false for an unknown code.
  Future<bool> join(String rawCode) async {
    final c = normalise(rawCode);
    if (c.length != 20) return false;
    final r = await _client.get(
      Uri.parse('$server/v1/changes?since=0'),
      headers: _auth(c),
    );
    if (r.statusCode == 404 || r.statusCode == 400) return false;
    if (r.statusCode != 200) throw SyncException('server ${r.statusCode}');
    await _enable(c);
    return true;
  }

  Future<void> _enable(String c) async {
    await _meta!.putAll({'code': c, 'cursor': 0});
    // Everything here goes up once; the newer copy of each entry wins.
    final ids = <String>{};
    Future<void> collect(String kind, Box<dynamic> box, String prefix) async {
      for (final key in box.keys) {
        final id = '$kind|$prefix$key';
        ids.add(id);
        if (_meta!.get('u|$id') == null) {
          final v = box.get(key);
          final ts = v is Map
              ? ((kind == 'h' ? v['timestamp'] : v['updatedAt']) as int? ?? 1)
              : 1;
          await _meta!.put('u|$id', ts);
        }
      }
    }

    final profileIds = _profiles == null
        ? [_active]
        : _profiles!.keys.map((k) => '$k').toList();
    if (!profileIds.contains(_active)) profileIds.add(_active);
    for (final profile in profileIds) {
      for (final kind in const ['h', 'b']) {
        final t = await _target(kind, '${_prefix(profile)}x');
        if (t != null) await collect(kind, t.$1, _prefix(profile));
      }
    }
    if (_profiles != null) await collect('p', _profiles!, '');
    for (final k in syncedKeys) {
      if (_settings?.containsKey(k) ?? false) {
        final id = 'k|$k';
        ids.add(id);
        if (_meta!.get('u|$id') == null) await _meta!.put('u|$id', 1);
      }
    }
    _addPending(ids);
    status.value++;
    await sync();
  }

  /// Stops syncing on this device; what it holds stays.
  Future<void> stop() async {
    await _meta!.deleteAll(['code', 'cursor', 'pending', 'lastSync']);
    lastError = null;
    status.value++;
  }

  /// Sends this device's changes, then takes the others'.
  Future<void> sync() async {
    final c = code;
    if (c == null || _history == null) return;
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      do {
        _again = false;
        await _push(c);
        await _pull(c);
      } while (_again);
      await _meta!.put('lastSync', DateTime.now().millisecondsSinceEpoch);
      lastError = null;
    } catch (e) {
      lastError = syncErrorText(e);
    } finally {
      _running = false;
      status.value++;
    }
  }

  Future<void> _push(String c) async {
    final pending = _pending.toList();
    for (var i = 0; i < pending.length; i += 400) {
      final batch = pending.sublist(i, min(i + 400, pending.length));
      final entries = <Map<String, dynamic>>[];
      final sent = <String, int>{};
      for (final id in batch) {
        final cut = id.indexOf('|');
        final kind = id.substring(0, cut);
        final key = id.substring(cut + 1);
        final t = await _target(kind, key);
        final value = t?.$1.get(t.$2);
        final updatedAt =
            _meta!.get('u|$id') as int? ??
            DateTime.now().millisecondsSinceEpoch;
        sent[id] = updatedAt;
        entries.add({
          'kind': kind,
          'key': key,
          'updatedAt': updatedAt,
          'deleted': value == null,
          if (value != null)
            'data': kind == 'k' ? {'v': _seal(c, '$value')} : _jsonSafe(value),
        });
      }
      final r = await _client.post(
        Uri.parse('$server/v1/push'),
        headers: _auth(c),
        body: jsonEncode({'entries': entries}),
      );
      if (r.statusCode == 404) {
        await stop();
        throw SyncException('unknown code');
      }
      if (r.statusCode != 200) throw SyncException('server ${r.statusCode}');
      // A change made while this was on its way stays pending.
      final left = _pending
        ..removeWhere(
          (id) => sent[id] != null && sent[id] == _meta!.get('u|$id'),
        );
      await _meta!.put('pending', left.toList());
    }
  }

  Future<void> _pull(String c) async {
    final since = _meta!.get('cursor') as int? ?? 0;
    final r = await _client.get(
      Uri.parse('$server/v1/changes?since=$since'),
      headers: _auth(c),
    );
    if (r.statusCode != 200) throw SyncException('server ${r.statusCode}');
    final body = jsonDecode(r.body) as Map<String, dynamic>;
    var changed = false;
    var keysChanged = false;
    for (final e in (body['entries'] as List).cast<Map<String, dynamic>>()) {
      final kind = e['kind'] as String;
      if (!const {'h', 'b', 'p', 'k'}.contains(kind)) continue;
      final syncKey = e['key'] as String;
      final id = '$kind|$syncKey';
      final theirs = (e['updatedAt'] as num).toInt();
      final ours = _meta!.get('u|$id') as int? ?? 0;
      if (theirs <= ours) continue;
      final t = await _target(kind, syncKey);
      if (t == null) continue;
      final (box, key) = t;
      if (e['deleted'] == true) {
        if (box.containsKey(key)) {
          _suppress.add(id);
          await box.delete(key);
        }
        if (kind == 'k') keysChanged = true;
        // The profile in use here keeps its boxes until the app next starts
        // (it then falls back to the first profile).
        if (kind == 'p' && key != _active) {
          _otherBoxes.remove(Profiles.historyBoxOf(key));
          _otherBoxes.remove(Profiles.libraryBoxOf(key));
          await Profiles.dropData(key);
        }
      } else if (kind == 'k') {
        final sealed = (e['data'] as Map?)?['v'] as String?;
        final plain = sealed == null ? null : _open(c, sealed);
        if (plain == null) continue;
        _suppress.add(id);
        await box.put(key, plain);
        keysChanged = true;
      } else {
        _suppress.add(id);
        await box.put(key, e['data']);
      }
      await _meta!.put('u|$id', theirs);
      if (kind != 'p' && _split(syncKey).$1 == _active) changed = true;
    }
    await _meta!.put('cursor', (body['seq'] as num).toInt());
    if (keysChanged) {
      _onKeysChanged();
      keysArrived.value++;
    }
    if (changed || keysChanged) {
      if (changed) _onHistoryChanged();
      remoteChanges.value++;
    }
  }

  /// AES-256-GCM with a key made from the sync code (never sent: the server
  /// gets only its hash, and a different one).
  static Uint8List _keyFor(String code) => Uint8List.fromList(
    hash.sha256.convert(utf8.encode('skystream-sync-keys:$code')).bytes,
  );

  @visibleForTesting
  static String seal(String code, String plain) => _seal(code, plain);
  @visibleForTesting
  static String? open(String code, String sealed) => _open(code, sealed);

  static String _seal(String code, String plain) {
    final nonce = Uint8List.fromList(
      List.generate(12, (_) => Random.secure().nextInt(256)),
    );
    final gcm = pc.GCMBlockCipher(pc.AESEngine())
      ..init(
        true,
        pc.AEADParameters(
          pc.KeyParameter(_keyFor(code)),
          128,
          nonce,
          Uint8List(0),
        ),
      );
    final out = gcm.process(Uint8List.fromList(utf8.encode(plain)));
    return base64.encode([...nonce, ...out]);
  }

  static String? _open(String code, String sealed) {
    try {
      final bytes = base64.decode(sealed);
      final gcm = pc.GCMBlockCipher(pc.AESEngine())
        ..init(
          false,
          pc.AEADParameters(
            pc.KeyParameter(_keyFor(code)),
            128,
            Uint8List.fromList(bytes.sublist(0, 12)),
            Uint8List(0),
          ),
        );
      return utf8.decode(gcm.process(Uint8List.fromList(bytes.sublist(12))));
    } catch (_) {
      return null;
    }
  }

  static Object? _jsonSafe(Object? v) {
    if (v is Map) {
      return {for (final e in v.entries) '${e.key}': _jsonSafe(e.value)};
    }
    if (v is List) return v.map(_jsonSafe).toList();
    if (v == null || v is num || v is String || v is bool) return v;
    return v.toString();
  }

  /// The devices in this sync, most recently synced first.
  Future<List<SyncDevice>> devices() async {
    final c = code;
    if (c == null) return const [];
    final r = await _client.get(
      Uri.parse('$server/v1/devices'),
      headers: _auth(c),
    );
    if (r.statusCode != 200) throw SyncException('server ${r.statusCode}');
    final list =
        (jsonDecode(r.body) as Map<String, dynamic>)['devices'] as List;
    return [
      for (final d in list.cast<Map<String, dynamic>>())
        SyncDevice(
          id: d['id'] as String,
          name: Uri.decodeComponent(d['name'] as String),
          lastSeen: DateTime.fromMillisecondsSinceEpoch(
            (d['lastSeen'] as num).toInt(),
          ),
          isThis: d['id'] == deviceId,
        ),
    ];
  }

  /// Takes a device off the list (it reappears if it syncs again).
  Future<void> forgetDevice(String id) async {
    final c = code;
    if (c == null) return;
    await _client.delete(
      Uri.parse('$server/v1/devices/$id'),
      headers: _auth(c),
    );
  }

  // --- Pairing a device by PIN (no code typed on a TV remote) ---

  /// A PIN for this device to show; another device enters it.
  Future<String> requestPin() async {
    final r = await _client.post(Uri.parse('$server/v1/pair'));
    if (r.statusCode != 200) throw SyncException('server ${r.statusCode}');
    return (jsonDecode(r.body) as Map<String, dynamic>)['pin'] as String;
  }

  /// Joins once another device has approved [pin]: true when joined, false
  /// while waiting, null when the PIN expired.
  Future<bool?> checkPin(String pin) async {
    final r = await _client.get(Uri.parse('$server/v1/pair/$pin'));
    if (r.statusCode == 404) return null;
    if (r.statusCode != 200) return false;
    final c = (jsonDecode(r.body) as Map<String, dynamic>)['code'] as String?;
    if (c == null) return false;
    return join(c);
  }

  /// Lets the device showing [pin] join this device's sync.
  Future<bool> approvePin(String pin) async {
    final c = code;
    if (c == null) return false;
    final r = await _client.post(
      Uri.parse('$server/v1/pair/${pin.trim()}'),
      headers: _auth(c),
    );
    return r.statusCode == 200;
  }
}

/// What went wrong, without the exception's wrapping and the address.
String syncErrorText(Object e) {
  final text = e.toString();
  if (e is TimeoutException) return 'no answer from the server';
  if (text.contains('Failed host lookup')) {
    return "the server's address wasn't found (DNS)";
  }
  if (e is http.ClientException) {
    return e.message
        .replaceFirst('SocketException: ', '')
        .split(', address')
        .first;
  }
  return text;
}

/// Tries again, on a new connection, when one fails: a device that slept, or
/// changed network, has dead ones it doesn't know of.
class RetryOnceClient extends http.BaseClient {
  RetryOnceClient([http.Client Function()? make])
    : _make = make ?? http.Client.new;

  static const Duration patience = Duration(seconds: 15);

  final http.Client Function() _make;
  http.Client? _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request is! http.Request) return (_inner ??= _make()).send(request);
    final again = http.Request(request.method, request.url)
      ..headers.addAll(request.headers)
      ..bodyBytes = request.bodyBytes
      ..followRedirects = request.followRedirects;
    try {
      return await (_inner ??= _make()).send(request).timeout(patience);
    } on Exception {
      _inner?.close();
      final fresh = _inner = _make();
      return await fresh.send(again).timeout(patience);
    }
  }

  @override
  void close() => _inner?.close();
}

class SyncDevice {
  const SyncDevice({
    required this.id,
    required this.name,
    required this.lastSeen,
    required this.isThis,
  });
  final String id;
  final String name;
  final DateTime lastSeen;
  final bool isThis;
}

class SyncException implements Exception {
  SyncException(this.message);
  final String message;
  @override
  String toString() => message;
}
