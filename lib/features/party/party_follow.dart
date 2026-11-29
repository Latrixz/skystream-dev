import 'package:flutter/foundation.dart';

/// What this device's player is doing.
@immutable
class PartyLocal {
  const PartyLocal({
    required this.position,
    this.playing = false,
    this.loading = false,
    this.seeking = false,
    this.ended = false,
    this.speed = 1,
  });

  /// Seconds.
  final double position;

  /// Playing or rebuffering, rather than paused.
  final bool playing;

  /// Not showing pictures though it should: opening, or stalled.
  final bool loading;
  final bool seeking;
  final bool ended;
  final double speed;

  PartyLocal at(double position) => PartyLocal(
    position: position,
    playing: playing,
    loading: loading,
    seeking: seeking,
    ended: ended,
    speed: speed,
  );
}

/// What it should do to be in step.
@immutable
class PartyStep {
  const PartyStep({this.play, this.seekTo, this.speed});

  /// True to play, false to pause, null to leave it.
  final bool? play;
  final double? seekTo;
  final double? speed;

  static const none = PartyStep();

  @override
  bool operator ==(Object other) =>
      other is PartyStep &&
      other.play == play &&
      other.seekTo == seekTo &&
      other.speed == speed;

  @override
  int get hashCode => Object.hash(play, seekTo, speed);

  @override
  String toString() => 'PartyStep(play: $play, seek: $seekTo, speed: $speed)';
}

/// Where a player is between its reports, which come once a second and now
/// and then say nonsense for a moment (VLC after a change of speed: 1594 s in
/// the 152nd).
class PartyPosition {
  double? _said;
  DateTime? _saidAt;
  int _odd = 0;

  /// The position now, from what the player last reported, or null while what
  /// it says can't be believed.
  double? read(PartyLocal local, DateTime now) {
    final said = _said;
    final at = _saidAt;
    if (!local.playing || local.loading || said == null || at == null) {
      _note(local.position, now);
      _saidAt = now;
      return local.position;
    }
    final since = now.difference(at).inMilliseconds / 1000;
    if (local.position == said) {
      // Not heard since: played on, for as long as that is likely.
      return said + since.clamp(0, 1.5) * local.speed;
    }
    final expected = said + since * local.speed;
    // Believed once it keeps saying so: a seek, or a real stop.
    if ((local.position - expected).abs() > 3 && ++_odd < 3) return null;
    _note(local.position, now);
    return local.position;
  }

  void _note(double position, DateTime now) {
    _odd = 0;
    if (_said == position) return;
    _said = position;
    _saidAt = now;
  }

  /// A jump: what came before says nothing about what comes.
  void forget() {
    _said = null;
    _saidAt = null;
    _odd = 0;
  }
}

/// Keeps one player in step with its room. A small difference is run down by
/// playing a touch faster or slower, which nobody notices; only a large one is
/// jumped, as a jump makes a stream load again.
class PartyFollow {
  /// In step; nothing to do.
  static const double close = 0.2;

  /// Enough to start running it down.
  static const double off = 0.6;

  /// Enough to jump: at this pace more would take half a minute to run down.
  static const double far = 2.5;

  static const double faster = 1.08;
  static const double slower = 0.92;

  /// Left alone after a jump, for the player to load there.
  static const Duration rest = Duration(seconds: 6);

  DateTime? _jumpedAt;
  bool _nudging = false;
  int _offFor = 0;

  /// How long the last jump took to show pictures: the next aims that far
  /// ahead, else it lands behind again.
  double _cost = 0.5;
  bool _landing = false;

  /// The next step towards [target] (seconds), [running] or held there.
  PartyStep step(
    PartyLocal local, {
    required double target,
    required bool running,
    required DateTime now,
  }) {
    if (local.loading || local.seeking || local.ended) {
      if (_nudging) {
        _nudging = false;
        return const PartyStep(speed: 1);
      }
      return PartyStep.none;
    }
    final jumped = _jumpedAt;
    if (_landing && jumped != null) {
      _landing = false;
      final took = now.difference(jumped).inMilliseconds / 1000;
      _cost = (_cost * 0.5 + took * 0.5).clamp(0.2, 5);
    }
    final play = local.playing == running ? null : running;
    final drift = local.position - target;
    final resting = jumped != null && now.difference(jumped) < rest;

    if (!running) {
      // Held: everyone stands on the same picture, to start together.
      final speed = _unnudge(local);
      if (drift.abs() > 1.5 && !resting) {
        _jump(now);
        return PartyStep(play: play, seekTo: target, speed: speed);
      }
      return PartyStep(play: play, speed: speed);
    }
    if (drift.abs() > far && !resting) {
      _jump(now);
      return PartyStep(
        play: play,
        seekTo: target + _cost,
        speed: _unnudge(local),
      );
    }
    // Off for a second and more, not for one look.
    _offFor = drift.abs() > off ? _offFor + 1 : 0;
    if (_nudging ? drift.abs() > close : _offFor >= 3) {
      _nudging = true;
      final speed = drift > 0 ? slower : faster;
      return PartyStep(play: play, speed: _is(local, speed) ? null : speed);
    }
    return PartyStep(play: play, speed: _unnudge(local));
  }

  void _jump(DateTime now) {
    _jumpedAt = now;
    _landing = true;
    _nudging = false;
  }

  /// Back to normal speed, where this or the viewer left another.
  double? _unnudge(PartyLocal local) {
    _nudging = false;
    return _is(local, 1) ? null : 1;
  }

  /// The engine says 1.0800000429 for 1.08.
  static bool _is(PartyLocal local, double speed) =>
      (local.speed - speed).abs() < 0.01;
}
