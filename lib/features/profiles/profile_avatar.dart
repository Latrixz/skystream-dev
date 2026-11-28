import 'package:flutter/material.dart';

import 'profiles.dart';

/// The built-in profile pictures: a colour and an icon each. Picked by index,
/// which is all a profile stores (and syncs).
const List<(Color, Color, IconData)> profileAvatars = [
  (Color(0xFFE50914), Color(0xFF8B0000), Icons.sentiment_satisfied_alt_rounded),
  (Color(0xFF1E88E5), Color(0xFF0D47A1), Icons.rocket_launch_rounded),
  (Color(0xFF43A047), Color(0xFF1B5E20), Icons.eco_rounded),
  (Color(0xFFFB8C00), Color(0xFFE65100), Icons.pets_rounded),
  (Color(0xFF8E24AA), Color(0xFF4A148C), Icons.auto_awesome_rounded),
  (Color(0xFF00ACC1), Color(0xFF006064), Icons.waves_rounded),
  (Color(0xFFFDD835), Color(0xFFF57F17), Icons.wb_sunny_rounded),
  (Color(0xFFD81B60), Color(0xFF880E4F), Icons.favorite_rounded),
  (Color(0xFF5E35B1), Color(0xFF311B92), Icons.nightlight_round),
  (Color(0xFF6D4C41), Color(0xFF3E2723), Icons.coffee_rounded),
  (Color(0xFF546E7A), Color(0xFF263238), Icons.sports_esports_rounded),
  (Color(0xFF00897B), Color(0xFF004D40), Icons.music_note_rounded),
];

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
    final (a, b, icon) = profileAvatars[avatar % profileAvatars.length];
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.18),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [a, b],
                ),
              ),
              child: Icon(icon, color: Colors.white, size: size * 0.55),
            ),
          ),
          if (locked)
            Positioned(
              right: size * 0.06,
              bottom: size * 0.06,
              child: Icon(
                Icons.lock_rounded,
                color: Colors.white,
                size: size * 0.22,
              ),
            ),
        ],
      ),
    );
  }
}
