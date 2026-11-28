import 'package:flutter/material.dart';

import 'profiles.dart';

/// How many built-in profile pictures there are (assets/avatars/). A profile
/// stores (and syncs) only the picture's number, so a number must keep meaning
/// the same picture: new ones are added at the end.
const int profileAvatarCount = 40;

/// The first pictures were flat drawings (.png); the 3D set (.webp) follows.
const int _flatAvatarCount = 16;

/// The order the picker offers them in: the 3D set first.
final List<int> profileAvatarOrder = [
  for (var i = _flatAvatarCount; i < profileAvatarCount; i++) i,
  for (var i = 0; i < _flatAvatarCount; i++) i,
];

String profileAvatarAsset(int avatar) {
  final i = avatar % profileAvatarCount;
  final ext = i < _flatAvatarCount ? 'png' : 'webp';
  return 'assets/avatars/avatar_${(i + 1).toString().padLeft(2, '0')}.$ext';
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.avatar,
    this.size = 96,
    this.locked = false,
  });

  /// [Profile.avatar].
  final int avatar;
  final double size;
  final bool locked;

  factory ProfileAvatar.of(
    Profile p, {
    double size = 96,
    bool showLock = false,
  }) =>
      ProfileAvatar(avatar: p.avatar, size: size, locked: showLock && p.locked);

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(size * 0.18),
              child: Image.asset(
                profileAvatarAsset(avatar),
                fit: BoxFit.cover,
                cacheWidth: (size * dpr).round(),
                filterQuality: FilterQuality.medium,
              ),
            ),
          ),
          if (locked)
            Positioned(
              right: size * 0.05,
              bottom: size * 0.05,
              child: Container(
                padding: EdgeInsets.all(size * 0.04),
                decoration: const BoxDecoration(
                  color: Color(0xCC000000),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_rounded,
                  color: Colors.white,
                  size: size * 0.16,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
