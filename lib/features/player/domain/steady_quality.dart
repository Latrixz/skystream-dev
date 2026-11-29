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

  bool _steady = true;
  bool _stalled = false;
  final List<DateTime> _stalls = [];

  bool get steady => _steady;

  /// Takes whether playback stands [stalled] for want of data. True once, when
  /// it has so often that one quality is given up.
  bool sample({required bool stalled, required DateTime now}) {
    final began = stalled && !_stalled;
    _stalled = stalled;
    if (!began || !_steady) return false;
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
    _stalled = false;
    _stalls.clear();
  }
}
