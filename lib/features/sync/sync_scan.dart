import 'package:flutter/foundation.dart';

import 'cloud_sync.dart';

/// What one of the app's QR codes says: a sync to join, or the PIN of a device
/// that wants to be added to this one's sync.
@immutable
class SyncScan {
  const SyncScan.code(String this.code) : pin = null;
  const SyncScan.pin(String this.pin) : code = null;

  final String? code;
  final String? pin;

  /// The QR of a device that syncs. Opens a page with the code in a plain
  /// camera app.
  static String codeLink(String code) =>
      '${CloudSync.server}/join#${CloudSync.pretty(code)}';

  /// The QR of a device showing a PIN.
  static String pinLink(String pin) => '${CloudSync.server}/pair#$pin';

  /// Null when [raw] is something else.
  static SyncScan? parse(String? raw) {
    final text = raw?.trim() ?? '';
    const pair = '${CloudSync.server}/pair#';
    if (text.startsWith(pair)) {
      final pin = text.substring(pair.length);
      return RegExp(r'^\d{6}$').hasMatch(pin) ? SyncScan.pin(pin) : null;
    }
    const join = '${CloudSync.server}/join#';
    final code = text.startsWith(join) ? text.substring(join.length) : text;
    if (!RegExp(r'^[A-Za-z0-9]{4}(-?[A-Za-z0-9]{4}){4}$').hasMatch(code)) {
      return null;
    }
    return SyncScan.code(CloudSync.normalise(code));
  }
}
