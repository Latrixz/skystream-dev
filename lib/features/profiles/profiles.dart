import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// A person's own Continue Watching and bookmarks, Netflix style.
///
/// The list of profiles lives in 'profiles_box' and syncs with the household
/// (see CloudSync, kind 'p'); which profile this device is on lives in
/// 'profile_local' and does not. Each profile has its own history and library
/// boxes; the first profile ([mainId]) keeps the boxes the app always had, so
/// nothing moves when profiles arrive.
class Profiles {
  Profiles._();

  static const String mainId = 'main';

  /// The first profile's picture until someone picks one: the 3D robot.
  static const int defaultAvatar = 20;
  static const String _listBox = 'profiles_box';
  static const String _localBox = 'profile_local';

  static Box<dynamic>? _list;
  static Box<dynamic>? _local;
  static bool _watching = false;

  /// Bumped when the list changes (edits here or from another device).
  static final ValueNotifier<int> changed = ValueNotifier<int>(0);

  /// Whether this run already passed the active profile's PIN.
  static bool unlocked = false;

  /// Whether this run is past "Who's watching?" (see ProfileGate): someone
  /// picked, or there was nothing to ask. Kept while the process lives, so
  /// coming back from the background or restarting the tree asks nothing.
  static bool launchAsked = false;

  /// Whether to ask who's watching when the app starts, with two profiles or
  /// more. Per device: a shared TV asks, someone's own phone needn't.
  static bool get askAtLaunch => (_local?.get('askAtLaunch') as bool?) ?? true;

  static Future<void> setAskAtLaunch(bool value) async {
    await _local!.put('askAtLaunch', value);
    changed.value++;
  }

  /// Whether the app itself is showing, not the profile gate.
  static bool get gatePassed => launchAsked && (!active.locked || unlocked);

  static Box<dynamic> get listBox => _list!;

  static Future<void> init() async {
    if (_list?.isOpen != true) {
      _list = await Hive.openBox<dynamic>(_listBox);
      _watching = false;
    }
    if (_local?.isOpen != true) _local = await Hive.openBox<dynamic>(_localBox);
    if (_list!.isEmpty) {
      await _list!.put(mainId, {
        'id': mainId,
        'name': '',
        'avatar': defaultAvatar,
        'updatedAt': 1,
      });
    }
    if (!_watching) {
      _watching = true;
      _list!.watch().listen((_) => changed.value++);
    }
    if (byId(activeId) == null) await _local!.put('active', mainId);
  }

  static List<Profile> get all {
    final out = <Profile>[];
    for (final v in _list?.values ?? const <dynamic>[]) {
      if (v is Map) out.add(Profile.fromMap(v));
    }
    out.sort((a, b) {
      if (a.id == mainId) return -1;
      if (b.id == mainId) return 1;
      return a.createdAt.compareTo(b.createdAt);
    });
    return out;
  }

  static Profile? byId(String id) {
    final v = _list?.get(id);
    return v is Map ? Profile.fromMap(v) : null;
  }

  static String get activeId => (_local?.get('active') as String?) ?? mainId;

  static Profile get active =>
      byId(activeId) ?? byId(mainId) ?? const Profile(id: mainId, name: '');

  /// Makes [id] this device's profile; the app restarts to load its boxes.
  static Future<void> setActive(String id) async {
    await _local!.put('active', id);
    unlocked = true;
    launchAsked = true;
  }

  static String historyBoxOf(String id) =>
      id == mainId ? 'history_box' : 'history_box_$id';
  static String libraryBoxOf(String id) =>
      id == mainId ? 'library_box' : 'library_box_$id';

  static Future<Profile> create(String name, int avatar) async {
    final r = Random.secure();
    const chars = 'abcdefghjkmnpqrstuvwxyz23456789';
    final id = List.generate(10, (_) => chars[r.nextInt(chars.length)]).join();
    final now = DateTime.now().millisecondsSinceEpoch;
    final p = Profile(id: id, name: name, avatar: avatar, createdAt: now);
    await _list!.put(id, p.toMap(now));
    return p;
  }

  static Future<void> update(Profile p) =>
      _list!.put(p.id, p.toMap(DateTime.now().millisecondsSinceEpoch));

  /// Removes a profile and its history and bookmarks from this device (and,
  /// through sync, from the others). The first profile can't be removed.
  static Future<void> remove(String id) async {
    if (id == mainId) return;
    await _list!.delete(id);
    await dropData(id);
    if (activeId == id) await _local!.put('active', mainId);
  }

  /// Deletes a profile's boxes from disk (also when another device removed it).
  static Future<void> dropData(String id) async {
    if (id == mainId) return;
    // Its tracker logins on this device (see SecureTokenStorage.scoped).
    try {
      const secure = FlutterSecureStorage();
      final all = await secure.readAll();
      for (final key in all.keys) {
        if (key.startsWith('profile.$id.')) await secure.delete(key: key);
      }
    } catch (_) {}
    for (final name in [historyBoxOf(id), libraryBoxOf(id)]) {
      try {
        await Hive.deleteBoxFromDisk(name);
      } catch (_) {}
    }
  }

  static String hashPin(String id, String pin) =>
      sha256.convert(utf8.encode('skystream-profile:$id:$pin')).toString();

  static bool pinMatches(Profile p, String pin) =>
      p.pinHash == null || p.pinHash == hashPin(p.id, pin);
}

@immutable
class Profile {
  const Profile({
    required this.id,
    required this.name,
    this.avatar = 0,
    this.pinHash,
    this.createdAt = 0,
  });

  final String id;
  final String name;
  final int avatar;
  final String? pinHash;
  final int createdAt;

  bool get locked => pinHash != null;

  factory Profile.fromMap(Map<dynamic, dynamic> m) => Profile(
    id: m['id'] as String,
    name: (m['name'] as String?) ?? '',
    avatar: _pictureOf(m),
    pinHash: m['pin'] as String?,
    createdAt: (m['createdAt'] as int?) ?? 0,
  );

  /// A first profile nobody has edited (updatedAt 1) wears today's default even
  /// where an older build stored picture 0. Decided on reading: writing it
  /// would sync out as a change and could replace another device's edits.
  static int _pictureOf(Map<dynamic, dynamic> m) {
    final avatar = m['avatar'] as int?;
    final untouched = m['id'] == Profiles.mainId && m['updatedAt'] == 1;
    if (untouched && (avatar ?? 0) == 0) return Profiles.defaultAvatar;
    return avatar ?? 0;
  }

  Map<String, dynamic> toMap(int updatedAt) => {
    'id': id,
    'name': name,
    'avatar': avatar,
    if (pinHash != null) 'pin': pinHash,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  Profile copyWith({
    String? name,
    int? avatar,
    String? pinHash,
    bool clearPin = false,
  }) => Profile(
    id: id,
    name: name ?? this.name,
    avatar: avatar ?? this.avatar,
    pinHash: clearPin ? null : (pinHash ?? this.pinHash),
    createdAt: createdAt,
  );
}
