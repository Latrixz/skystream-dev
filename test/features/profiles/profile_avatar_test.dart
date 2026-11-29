import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/features/profiles/profile_avatar.dart';

void main() {
  test('every picture number has a file', () {
    for (var i = 0; i < profileAvatarCount; i++) {
      expect(File(profileAvatarAsset(i)).existsSync(), isTrue, reason: '$i');
    }
  });

  test('the pictures profiles already use keep their numbers', () {
    expect(profileAvatarAsset(0), 'assets/avatars/avatar_01.png');
    expect(profileAvatarAsset(15), 'assets/avatars/avatar_16.png');
    expect(profileAvatarAsset(16), 'assets/avatars/avatar_17.webp');
    expect(profileAvatarAsset(39), 'assets/avatars/avatar_40.webp');
  });

  test('the picker offers each picture once, the 3D set first', () {
    expect(profileAvatarOrder.toSet().length, profileAvatarCount);
    expect(profileAvatarOrder.length, profileAvatarCount);
    expect(profileAvatarOrder.first, 16);
  });
}
