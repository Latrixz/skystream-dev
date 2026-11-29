import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One message in a party.
@immutable
class PartyChat {
  const PartyChat({
    required this.n,
    required this.from,
    required this.name,
    required this.text,
    this.avatar = 0,
  });

  /// Counts the room's messages.
  final int n;
  final String from;
  final String name;
  final String text;
  final int avatar;

  static PartyChat? fromJson(Object? j) {
    if (j is! Map) return null;
    final n = j['n'];
    final from = j['from'];
    final text = j['x'];
    if (n is! int || from is! String || text is! String || text.isEmpty) {
      return null;
    }
    return PartyChat(
      n: n,
      from: from,
      name: j['name'] is String ? j['name'] as String : '',
      avatar: j['avatar'] is int ? j['avatar'] as int : 0,
      text: text,
    );
  }
}

/// The longest message the room takes.
const int kPartyChatLength = 120;

enum BulletSize { small, medium, large }

enum BulletSpeed { slow, medium, fast }

/// How this device shows messages over the video. Nobody else's concern.
@immutable
class PartyChatStyle {
  const PartyChatStyle({
    this.show = true,
    this.size = BulletSize.medium,
    this.speed = BulletSpeed.medium,
    this.opacity = 1,
  });

  final bool show;
  final BulletSize size;
  final BulletSpeed speed;
  final double opacity;

  double get fontSize => switch (size) {
    BulletSize.small => 15,
    BulletSize.medium => 20,
    BulletSize.large => 27,
  };

  /// How long one takes to cross the picture's width.
  Duration get crossing => switch (speed) {
    BulletSpeed.slow => const Duration(seconds: 12),
    BulletSpeed.medium => const Duration(seconds: 8),
    BulletSpeed.fast => const Duration(seconds: 5),
  };

  PartyChatStyle copyWith({
    bool? show,
    BulletSize? size,
    BulletSpeed? speed,
    double? opacity,
  }) => PartyChatStyle(
    show: show ?? this.show,
    size: size ?? this.size,
    speed: speed ?? this.speed,
    opacity: opacity ?? this.opacity,
  );

  static const String _key = 'watch_party_chat';

  static final ValueNotifier<PartyChatStyle> current = ValueNotifier(
    const PartyChatStyle(),
  );

  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_key);
      if (text != null) current.value = _from(jsonDecode(text));
    } catch (_) {}
  }

  static PartyChatStyle _from(Object? j) {
    if (j is! Map) return const PartyChatStyle();
    T pick<T extends Enum>(List<T> all, Object? name, T other) =>
        all.where((v) => v.name == name).firstOrNull ?? other;
    final opacity = j['opacity'];
    return PartyChatStyle(
      show: j['show'] != false,
      size: pick(BulletSize.values, j['size'], BulletSize.medium),
      speed: pick(BulletSpeed.values, j['speed'], BulletSpeed.medium),
      opacity: opacity is num ? opacity.toDouble().clamp(0.2, 1) : 1,
    );
  }

  static void set(PartyChatStyle style) {
    current.value = style;
    unawaited(_save(style));
  }

  static Future<void> _save(PartyChatStyle s) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({
          'show': s.show,
          'size': s.size.name,
          'speed': s.speed.name,
          'opacity': s.opacity,
        }),
      );
    } catch (_) {}
  }
}
