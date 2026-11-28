import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:skystream/features/profiles/profiles.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('profiles_test');
    Hive.init(dir.path);
    await Profiles.init();
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('the first profile keeps the boxes the app always had', () {
    expect(Profiles.activeId, Profiles.mainId);
    expect(Profiles.historyBoxOf(Profiles.mainId), 'history_box');
    expect(Profiles.libraryBoxOf(Profiles.mainId), 'library_box');
    expect(Profiles.all.single.id, Profiles.mainId);
  });

  test('a new profile has boxes of its own and can be switched to', () async {
    final kid = await Profiles.create('Kid', 3);
    expect(Profiles.historyBoxOf(kid.id), isNot('history_box'));
    expect(Profiles.all.map((p) => p.id), [Profiles.mainId, kid.id]);
    await Profiles.setActive(kid.id);
    expect(Profiles.active.name, 'Kid');
  });

  test('a PIN is stored hashed and checked', () async {
    final p = await Profiles.create('Mum', 1);
    await Profiles.update(p.copyWith(pinHash: Profiles.hashPin(p.id, '4821')));
    final locked = Profiles.byId(p.id)!;
    expect(locked.locked, isTrue);
    expect(locked.pinHash, isNot(contains('4821')));
    expect(Profiles.pinMatches(locked, '4821'), isTrue);
    expect(Profiles.pinMatches(locked, '0000'), isFalse);
  });

  test('removing the profile in use falls back to the first one', () async {
    final p = await Profiles.create('Guest', 2);
    await Profiles.setActive(p.id);
    await Profiles.remove(p.id);
    expect(Profiles.byId(p.id), isNull);
    expect(Profiles.activeId, Profiles.mainId);
    await Profiles.remove(Profiles.mainId);
    expect(Profiles.byId(Profiles.mainId), isNotNull);
  });

  test('the default picture shows until someone picks one', () async {
    expect(Profiles.active.avatar, Profiles.defaultAvatar);

    // As an older build left it: shown as today's default, not rewritten.
    final old = {'id': 'main', 'name': '', 'avatar': 0, 'updatedAt': 1};
    await Profiles.listBox.put('main', old);
    expect(Profiles.active.avatar, Profiles.defaultAvatar);
    expect(Profiles.listBox.get('main')['avatar'], 0);

    // Picture 0 picked by someone stays theirs.
    await Profiles.update(Profiles.active.copyWith(name: 'Mark', avatar: 0));
    expect(Profiles.active.avatar, 0);
  });
}
