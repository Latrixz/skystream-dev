/// Whether an HLS stream keeps to one quality.
///
/// libVLC's own choosing goes by how fast each piece came, and a server whose
/// pieces are small and slow to start fools it: it changed quality every two
/// to four seconds, and each change starts the decoder anew. One quality - the
/// best the device and the settings allow - plays without a hitch, until the
/// connection shows that it can't: then it is libVLC's to choose.
class SteadyQuality {
  static const int limit = 3;
  static const Duration within = Duration(minutes: 2);

  /// How long a stall lasts to count. A slow television too busy to hear from
  /// its player for a second reads as stalled for as long as it takes to hear.
  static const Duration real = Duration(milliseconds: 1500);

  bool _steady = true;
  DateTime? _since;
  final List<DateTime> _stalls = [];

  bool get steady => _steady;

  /// Takes whether playback stands [stalled] for want of data. True once, when
  /// it has so often that one quality is given up: as the last one ends.
  bool sample({required bool stalled, required DateTime now}) {
    if (stalled) {
      _since ??= now;
      return false;
    }
    final since = _since;
    _since = null;
    if (since == null || now.difference(since) < real || !_steady) return false;
    _stalls
      ..removeWhere((at) => now.difference(at) > within)
      ..add(now);
    if (_stalls.length < limit) return false;
    _steady = false;
    return true;
  }

  /// Another title or source: judged by itself.
  void reset() {
    _steady = true;
    _since = null;
    _stalls.clear();
  }
}
