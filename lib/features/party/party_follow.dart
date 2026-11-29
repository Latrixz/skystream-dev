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

/// Where a player is between its reports, which come about once a second, are
/// up to a second old, at times go back a little, and now and then say nonsense
/// for a moment (VLC after a change of speed: 1594 s in the 152nd).
class PartyPosition {
  double? _at;
  DateTime? _when;
  double? _said;
  int _odd = 0;
  DateTime? _behindSince;

  /// Older than this isn't a late report but a player that is behind.
  static const double _late = 1.2;

  /// The position now, from what the player last reported, or null while what
  /// it says can't be believed.
  double? read(PartyLocal local, DateTime now) {
    final said = local.position;
    final at = _at;
    final when = _when;
    if (!local.playing || local.loading || at == null || when == null) {
      return _take(said, now);
    }
    final ran = now.difference(when).inMilliseconds / 1000;
    final expected = at + ran * local.speed;
    if (said == _said) {
      // Not heard since: played on, for as long as that is likely.
      return ran <= 1.5 ? expected : at + 1.5 * local.speed;
    }
    // Believed once it keeps saying so: a seek, or a real stop.
    if ((said - expected).abs() > 3 && ++_odd < 3) return null;
    final behind = expected - said;
    if (behind > 0 && behind <= _late) {
      // A report as old as that says nothing new; one after another for long
      // enough says it plays behind.
      final since = _behindSince ??= now;
      if (behind < 0.35 || now.difference(since) < const Duration(seconds: 3)) {
        _odd = 0;
        _said = said;
        if (behind < 0.35) _behindSince = null;
        // Anchored anew, so that silence from here on is still noticed.
        _at = expected;
        _when = now;
        return expected;
      }
    }
    return _take(said, now);
  }

  double _take(double position, DateTime now) {
    _odd = 0;
    _behindSince = null;
    _said = position;
    _at = position;
    _when = now;
    return position;
  }

  /// A jump: what came before says nothing about what comes.
  void forget() {
    _at = null;
    _when = null;
    _said = null;
    _odd = 0;
    _behindSince = null;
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

  /// The most it waits for the rest when ahead; further off is jumped.
  static const double longest = 12;

  /// Left alone after a jump, for the player to load there.
  static const Duration rest = Duration(seconds: 6);

  DateTime? _jumpedAt;
  bool _nudging = false;
  bool _holding = false;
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
      _holding = false;
      // Held: everyone stands on the same picture, to start together.
      final speed = _unnudge(local);
      if (drift.abs() > 1.5 && !resting) {
        _jump(now);
        return PartyStep(play: play, seekTo: target, speed: speed);
      }
      return PartyStep(play: play, speed: speed);
    }
    // Ahead: it waits where it is, with what it has loaded, for the rest.
    if (_holding ? drift > close : (drift > far && drift <= longest)) {
      _holding = true;
      return PartyStep(
        play: local.playing ? false : null,
        speed: _unnudge(local),
      );
    }
    _holding = false;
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
    _holding = false;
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
