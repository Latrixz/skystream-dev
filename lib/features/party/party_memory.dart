import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The party this device is in, kept over a restart so that it can come back
/// as the same person - the host, if nobody took over meanwhile.
class PartyMemory {
  const PartyMemory({
    required this.code,
    required this.secret,
    required this.at,
    this.hostKey,
  });

  final String code;
  final String secret;
  final String? hostKey;
  final DateTime at;

  static const String _key = 'watch_party';

  /// As long as a room can last.
  static const Duration life = Duration(hours: 12);

  Future<void> keep() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'code': code,
        'secret': secret,
        'hostKey': ?hostKey,
        'at': at.millisecondsSinceEpoch,
      }),
    );
  }

  static Future<void> forget() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  /// The party left without meaning to, if it can still be on.
  static Future<PartyMemory?> recall({DateTime? now}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final text = prefs.getString(_key);
      if (text == null) return null;
      final j = jsonDecode(text) as Map<String, dynamic>;
      final at = DateTime.fromMillisecondsSinceEpoch(j['at'] as int);
      if ((now ?? DateTime.now()).difference(at) >= life) {
        await forget();
        return null;
      }
      return PartyMemory(
        code: j['code'] as String,
        secret: j['secret'] as String,
        hostKey: j['hostKey'] as String?,
        at: at,
      );
    } catch (_) {
      return null;
    }
  }
}
