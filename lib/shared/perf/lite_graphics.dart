import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lighter drawing for slow machines: Android TV boxes and projectors (e.g. a
/// MediaTek m7332 with 1.8 GB) and modest laptops.
///
/// Flutter's Impeller renderer keeps no raster cache, so every frame draws the
/// whole screen again: on those chips a Home frame took 25-29 ms to draw while
/// scrolling (60 fps needs < 16.7), and the banner's cross-fade cost about
/// twenty 35-55 ms frames each time it moved on. With this on, the costly
/// effects give way to cheap ones that look nearly the same: the banner cuts
/// between slides over a tiny stretched image instead of a blur, its dots jump,
/// posters clip without anti-aliasing, TMDB art comes at normal sizes, and the
/// list's bottom fade goes.
///
/// Settings > Light graphics: Auto (on for Android TV and for a computer with
/// 4 cores or fewer or under 8 GB), On or Off. Decided once, before the first
/// frame ([init]); a change restarts the app.
abstract final class LiteGraphics {
  static bool enabled = false;

  /// 'auto', 'on' or 'off'.
  static String mode = 'auto';

  /// What Auto decides on this machine.
  static bool autoOn = false;

  static const _key = 'light_graphics_mode';

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      if (saved == 'on' || saved == 'off') mode = saved!;
    } catch (_) {}
    try {
      autoOn = await _isSlowMachine();
    } catch (_) {
      autoOn = false;
    }
    enabled = mode == 'on' || (mode == 'auto' && autoOn);
  }

  static Future<void> setMode(String value) async {
    mode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, value);
  }

  static Future<bool> _isSlowMachine() async {
    final info = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final f = (await info.androidInfo).systemFeatures;
      return f.contains('android.software.leanback') ||
          f.contains('android.hardware.type.television');
    }
    if (!(Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
      return false;
    }
    int? ramMb;
    if (Platform.isWindows) {
      ramMb = (await info.windowsInfo).systemMemoryInMegabytes;
    } else if (Platform.isMacOS) {
      ramMb = (await info.macOsInfo).memorySize ~/ (1024 * 1024);
    } else {
      final m = RegExp(r'MemTotal:\s+(\d+)')
          .firstMatch(await File('/proc/meminfo').readAsString());
      if (m != null) ramMb = int.parse(m.group(1)!) ~/ 1024;
    }
    return slowComputer(cores: Platform.numberOfProcessors, ramMb: ramMb);
  }

  /// A computer Auto treats as slow: 4 cores or fewer, or under 8 GB (a
  /// reported 7.8 GB "8 GB" machine still counts as 8).
  static bool slowComputer({required int cores, int? ramMb}) =>
      cores <= 4 || (ramMb != null && ramMb > 0 && ramMb < 7000);
}
