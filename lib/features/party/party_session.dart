import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../core/addons/models/addon_meta.dart';
import '../../core/domain/entity/multimedia_item.dart';
import 'party_chat.dart';
import 'party_client.dart';
import 'party_debug.dart';
import 'party_follow.dart';
import 'party_memory.dart';
import 'party_room.dart';

/// The player, as a party needs it. The player screen is one.
abstract class PartyPlayer {
  /// What it is playing, or null when that can't be shared.
  PartyMedia? get media;
  PartyLocal get local;

  /// Whether the app is showing: in the background nobody is watching.
  bool get foreground;

  /// The version of [media] playing, once its length is known.
  PartyCut? get cut;

  /// Opens another link that may be [wanted]; false when none is left.
  Future<bool> partyTry(PartyCut wanted);

  Future<void> partyPlay();
  Future<void> partyPause();
  Future<void> partySeek(double seconds);
  Future<void> partySpeed(double speed);

  /// Opens what the room plays. False when this player can't (another title).
  Future<bool> partyOpen(PartyMedia media);
}

/// The watch party this device is in, if any.
class PartySession extends ChangeNotifier {
  PartySession({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static final PartySession instance = PartySession();

  /// Whether others can have [item] too: a source's title, not a live channel
  /// or something of this device's own.
  static bool canShare(MultimediaItem item) =>
      item.url.isNotEmpty &&
      item.contentType != MultimediaContentType.livestream &&
      item.source != kAddonItemSource &&
      !const {'Local', 'Remote', 'Torrent'}.contains(item.provider);

  final DateTime Function() _now;

  PartyClient? _client;
  PartyPlayer? _player;
  PartyFollow _follow = PartyFollow();
  final PartyPosition _position = PartyPosition();
  Timer? _timer;
  StreamSubscription<(String, String)>? _alive;
  StreamSubscription<PartyChat>? _chatAlive;
  final _chats = StreamController<PartyChat>.broadcast();

  /// Messages as they come, whichever room they are in.
  Stream<PartyChat> get chats => _chats.stream;

  /// Members this device hears nothing from.
  final Set<String> muted = {};
  PartyRoom? _room;

  PartyProblem? problem;

  /// The key of the room's title being looked for on this device's sources, and
  /// of one that none of them has.
  String? finding;
  String? missing;

  bool get hasPlayer => _player != null;

  void looking(PartyMedia? media) {
    finding = media?.key;
    if (media != null) missing = null;
    notifyListeners();
  }

  void notFound(PartyMedia media) {
    finding = null;
    missing = media.key;
    notifyListeners();
  }

  /// Back to what the room plays, after leaving its player or not finding it.
  void reopen() {
    _openedM = -1;
    missing = null;
    step();
  }

  /// Opens the room's title when no player is up, or the one up can't.
  Future<void> Function(PartyMedia media)? opener;

  /// The room's media this device has been sent to, to send it once.
  int _openedM = -1;
  DateTime? _movedAt;

  /// A player just opened: the host's takes the party to its title.
  bool _fresh = false;

  DateTime? _loadingSince;

  /// Said once for each stall.
  bool _waitTold = false;
  bool _awayTold = false;

  /// Said to be away from the player.
  bool _leftTold = false;

  /// Episodes the host has let follow each other without a sign of life.
  int _untouched = 0;

  /// When the party pauses unless someone shows they are there; null when it
  /// isn't being asked.
  DateTime? stillWatchingUntil;

  /// Paused for want of an answer.
  bool asleep = false;
  DateTime? _quietUntil;

  /// The host's version this last looked for here, whether that is over, and
  /// since when the player has shown another.
  (int, PartyCut)? _cutFor;
  bool _cutDone = false;
  bool _trying = false;
  DateTime? _cutSince;
  PartyCut? _cutSaid;

  /// The name of the host's last link: its next episode is likely from there.
  String? lastStream;

  /// Opening other links to find the host's version.
  bool matching = false;

  /// How long a length is watched before it is believed: a player opening a
  /// link tells the last one's for a moment.
  static const Duration cutAfter = Duration(milliseconds: 1500);

  /// The player's version, when it isn't the host's and can't be.
  PartyCut? otherCut;

  /// Seconds this device plays ahead of the room's clock, set by the viewer
  /// for another version.
  double shift = 0;

  void setShift(double seconds) {
    shift = seconds.clamp(-600, 600);
    notifyListeners();
    step();
  }

  /// What this last told the player, so its own word isn't taken for the
  /// viewer's.
  bool? _toldPlaying;
  DateTime _toldAt = DateTime.fromMillisecondsSinceEpoch(0);
  double? _toldSeek;
  bool? _wasPlaying;

  static const Duration tick = Duration(milliseconds: 500);

  /// How long a stall lasts before the others wait for it.
  static const Duration patience = Duration(seconds: 4);

  /// How many episodes in a row nobody touches before the host is asked, and
  /// how long they have to answer.
  static const int untouchedLimit = 3;
  static const Duration answerWithin = Duration(minutes: 1);

  bool get active => _client != null;
  String? get code => _client?.code;
  PartyRoom? get room => _room;
  PartyLink? get link => _client?.link.value;
  Stream<(String, String)> get reactions =>
      _client?.reactions ?? const Stream.empty();

  /// A guest who only follows: playback isn't theirs to change.
  bool get followsOnly => active && _room != null && !_room!.mayControl;

  /// Starts being in [client]'s room.
  void enter(PartyClient client) {
    leave();
    problem = null;
    _client = client;
    _openedM = -1;
    _openedFor.clear();
    _follow = PartyFollow();
    _forgetCut();
    lastStream = null;
    finding = null;
    missing = null;
    client.room.addListener(_roomChanged);
    client.link.addListener(_linkChanged);
    _alive = client.reactions.listen((_) => touched());
    _chatAlive = client.chats.listen((chat) {
      touched();
      _chats.add(chat);
    });
    client.chatLog.addListener(notifyListeners);
    _awayTold = false;
    touched();
    unawaited(_remember(client));
    _timer = Timer.periodic(tick, (_) => step());
    unawaited(client.open());
    notifyListeners();
  }

  Future<void> _remember(PartyClient client) async {
    try {
      await PartyMemory(
        code: client.code,
        secret: client.secret,
        hostKey: client.hostKey,
        at: _now(),
      ).keep();
    } catch (_) {}
  }

  /// Leaves for good; [forget] false keeps it to come back to.
  void leave({bool forget = true}) {
    final client = _client;
    if (client == null) return;
    _client = null;
    _room = null;
    _timer?.cancel();
    _timer = null;
    unawaited(_alive?.cancel());
    unawaited(_chatAlive?.cancel());
    client.chatLog.removeListener(notifyListeners);
    muted.clear();
    stillWatchingUntil = null;
    asleep = false;
    if (forget) unawaited(PartyMemory.forget().catchError((_) {}));
    client.room.removeListener(_roomChanged);
    client.link.removeListener(_linkChanged);
    client.leave();
    final player = _player;
    if (player != null && player.local.speed != 1) {
      unawaited(player.partySpeed(1));
    }
    notifyListeners();
  }

  void attach(PartyPlayer player) {
    _player = player;
    _forgetCut();
    _fresh = true;
    _wasPlaying = null;
    _loadingSince = null;
    _follow = PartyFollow();
    _position.forget();
    _playerChanged();
    if (active && _leftTold) _client!.sendWatching(true);
    _leftTold = false;
  }

  /// From inside a screen's building and going: told once that is over.
  void _playerChanged() => scheduleMicrotask(notifyListeners);

  void detach(PartyPlayer player) {
    if (_player != player) return;
    _player = null;
    _playerChanged();
    // What plays goes on for the rest, and they don't wait: whoever comes back
    // catches up as a joiner does.
    if (active) {
      _client!.sendWatching(false);
      _leftTold = true;
      _awayTold = false;
    }
  }

  void _linkChanged() {
    final client = _client;
    if (client == null) return;
    if (client.link.value == PartyLink.ended) {
      problem = client.problem;
      leave(forget: problem != PartyProblem.offline);
    } else {
      // The room takes whoever comes back for present.
      if (client.link.value != PartyLink.connected) _awayTold = false;
      notifyListeners();
    }
  }

  void _roomChanged() {
    _room = _client?.room.value;
    notifyListeners();
    step();
  }

  void react(String emoji) => _client?.react(emoji);
  void say(String text) => _client?.sendChat(text);

  /// The last messages, without those of muted members.
  List<PartyChat> get chatLog => [
    for (final c in _client?.chatLog.value ?? const <PartyChat>[])
      if (!muted.contains(c.from)) c,
  ];

  void mute(String id, {required bool on}) {
    on ? muted.add(id) : muted.remove(id);
    notifyListeners();
  }

  void setEveryone(bool everyone) => _client?.sendEveryone(everyone);

  /// The host offers what the player has on, to a room with nothing yet.
  void offer() {
    final media = _player?.media;
    final room = _room;
    if (media == null || room == null || !room.mayControl) return;
    if (room.media != null && _onRoomMedia(room, _player!)) return;
    // Once it shows, and where it starts is known: the party starts there.
    if (_player!.local.loading || _player!.local.seeking) return;
    _openedM = room.m + 1;
    _client!.sendMedia(media, position: _player!.local.position, ready: true);
  }

  // --- Whether anyone is there ---

  /// A key, a tap, a reaction: someone is watching.
  void touched() {
    _untouched = 0;
    if (stillWatchingUntil == null && !asleep) return;
    stillWatchingUntil = null;
    asleep = false;
    notifyListeners();
  }

  void _countUntouched(PartyRoom room) {
    if (!room.isHost) return;
    if (++_untouched < untouchedLimit) return;
    stillWatchingUntil = _now().add(answerWithin);
    notifyListeners();
  }

  void _checkAsleep(PartyRoom room, PartyPlayer player) {
    final until = stillWatchingUntil;
    if (until == null || _now().isBefore(until)) return;
    stillWatchingUntil = null;
    if (!room.isHost || !room.playing) return;
    asleep = true;
    _toldPlaying = false;
    _toldAt = _now();
    unawaited(player.partyPause());
    _say(player.local.position, false);
  }

  // --- What the viewer does on this device ---

  /// The player went from playing to paused or back, by whatever hand.
  void playingChanged(bool playing) {
    final was = _wasPlaying;
    _wasPlaying = playing;
    if (was == null || was == playing) return;
    final room = _room;
    final player = _player;
    if (room == null || player == null || room.media == null) return;
    // The system's pause, not the viewer's: the rest go on.
    if (!player.foreground) return;
    final told =
        _toldPlaying == playing &&
        _now().difference(_toldAt) < const Duration(seconds: 2);
    // Opening, a player starts and stops by itself.
    if (told || player.local.ended) return;
    if (player.local.loading && !(room.me?.ready ?? false)) return;
    if (playing == room.running) return;
    if (!_onRoomMedia(room, player) || !room.mayControl) return;
    _say(player.local.position, playing);
  }

  /// A seek to [seconds] began, by whatever hand.
  void seekBegan(double seconds) {
    final room = _room;
    final player = _player;
    _position.forget();
    if (room == null || player == null || room.media == null) return;
    final told = _toldSeek;
    if (told != null && (told - seconds).abs() < 1) {
      _toldSeek = null;
      return;
    }
    if (!player.foreground) return;
    if (player.local.loading && !(room.me?.ready ?? false)) return;
    if (!_onRoomMedia(room, player) || !room.mayControl) return;
    _say(seconds, room.playing);
  }

  /// The player moved to another title or episode.
  void mediaChanged() {
    final room = _room;
    final media = _player?.media;
    if (room == null || media == null) return;
    _loadingSince = null;
    if (_onRoomMedia(room, _player!)) return;
    if (!room.mayControl) return; // [step] brings it back.
    _move(room, media);
    _countUntouched(room);
  }

  void _move(
    PartyRoom room,
    PartyMedia media, {
    double position = 0,
    bool ready = false,
  }) {
    _openedM = room.m + 1;
    _movedAt = _now();
    _client!.sendMedia(media, position: position, ready: ready);
  }

  /// Titles this device opened for the room, by their own token: a source can
  /// name one otherwise than the host's does.
  final Map<String, String> _openedFor = {};

  /// [videoUrl] here is what [media] is there.
  void openedFor(PartyMedia media, String videoUrl) =>
      _openedFor[videoUrl] = media.key;

  bool _onRoomMedia(PartyRoom room, PartyPlayer player) {
    final mine = player.media;
    final theirs = room.media;
    if (mine == null || theirs == null) return false;
    return mine.key == theirs.key ||
        (mine.source == theirs.source && mine.videoUrl == theirs.videoUrl) ||
        _openedFor[mine.videoUrl] == theirs.key;
  }

  void _forgetCut() {
    _cutFor = null;
    _cutDone = false;
    _trying = false;
    _cutSince = null;
    _cutSaid = null;
    matching = false;
    otherCut = null;
    shift = 0;
  }

  /// Sees to it that everyone has the host's version. Whether this device is
  /// still looking for it.
  bool _checkCut(PartyRoom room, PartyPlayer player, DateTime now) {
    final mine = player.local.loading ? null : player.cut;
    if (room.isHost) {
      otherCut = null;
      shift = 0;
      if (mine == null || mine == room.cut) {
        _cutSince = null;
      } else if (mine != _cutSaid || room.cut == null) {
        _cutSince ??= now;
        if (now.difference(_cutSince!) >= cutAfter) {
          _cutSince = null;
          _cutSaid = mine;
          _client!.sendCut(mine);
        }
      }
      return false;
    }
    final want = room.cut;
    if (want == null) {
      if (_cutFor != null) _forgetCut();
      return false;
    }
    lastStream = want.stream;
    if (_cutFor != (room.m, want)) {
      _forgetCut();
      _cutFor = (room.m, want);
    }
    if (mine == null) {
      _cutSince = null;
      return !_cutDone;
    }
    if (mine.matches(want)) {
      _cutSince = null;
      _cutDone = true;
      if (otherCut != null || shift != 0) {
        otherCut = null;
        shift = 0;
        notifyListeners();
      }
      return false;
    }
    _cutSince ??= now;
    if (now.difference(_cutSince!) < cutAfter) return !_cutDone;
    if (_cutDone) {
      if (otherCut != mine) {
        otherCut = mine;
        notifyListeners();
      }
      return false;
    }
    if (!_trying) {
      _trying = true;
      if (!matching) {
        matching = true;
        notifyListeners();
      }
      final looked = _cutFor;
      unawaited(
        player.partyTry(want).then((opened) {
          if (_cutFor != looked) return;
          _trying = false;
          _cutSince = null;
          // A viewer's own pick after this stays.
          if (!opened) _cutDone = true;
        }),
      );
    }
    return true;
  }

  void _say(double local, bool playing) {
    final position = math.max(0.0, local - shift);
    final client = _client!;
    client.sendState(position: position, playing: playing);
    // As if it had been said back already, so nothing is undone meanwhile.
    _room = _room!.changed(
      position: position,
      playing: playing,
      at: client.serverNow,
    );
    _quietUntil = _now().add(const Duration(milliseconds: 700));
    notifyListeners();
  }

  void _tell(PartyPlayer player, bool play, DateTime now) {
    _toldPlaying = play;
    _toldAt = now;
    unawaited(play ? player.partyPlay() : player.partyPause());
  }

  /// When the clock was last set by this, the host's player.
  DateTime? _clockAt;

  int _commands = 0;

  /// Does what a debug file says, as if the viewer had.
  void _debugCommands(PartyPlayer player) {
    for (final line in partyDebugCommands().skip(_commands)) {
      _commands++;
      partyDebug('VIEWER $line');
      touched();
      switch (line.split(' ')) {
        case ['pause']:
          unawaited(player.partyPause());
        case ['play']:
          unawaited(player.partyPlay());
        case ['seek', final to]:
          unawaited(player.partySeek(double.parse(to)));
      }
    }
  }

  // --- Keeping in step ---

  void step() {
    final client = _client;
    final room = _room;
    if (client == null || room == null) return;
    final media = room.media;
    final player = _player;
    if (player == null && _awayTold) {
      // Not at the player: not away either.
      _awayTold = false;
      client.sendAway(false);
    }
    if (media == null) {
      if (kPartyDebug) {
        final l = player?.local;
        partyDebug(
          'nothing on yet; host ${room.isHost} player ${player != null} '
          'has ${player?.media?.key} loading ${l?.loading} '
          'seeking ${l?.seeking} playing ${l?.playing} at ${l?.position}',
        );
      }
      if (room.isHost) offer();
      return;
    }
    if (player == null) {
      if (_openedM != room.m) {
        _openedM = room.m;
        unawaited(opener?.call(media) ?? Future<void>.value());
      }
      return;
    }
    if (!_onRoomMedia(room, player)) {
      if (kPartyDebug) {
        partyDebug(
          'not on ${media.key}: ${player.media?.key} opened $_openedM m${room.m}',
        );
      }
      if (_openedM > room.m && room.mayControl) {
        // This device moved on and said so; said again if that was lost.
        final at = _movedAt;
        if (at == null || _now().difference(at) > const Duration(seconds: 5)) {
          _move(room, player.media!);
        }
        return;
      }
      if (_openedM == room.m) {
        final mine = player.media;
        if (_fresh &&
            room.isHost &&
            mine != null &&
            !player.local.loading &&
            !player.local.seeking) {
          _fresh = false;
          _move(room, mine, position: player.local.position, ready: true);
        }
        return;
      }
      _openedM = room.m;
      _fresh = false;
      unawaited(
        player.partyOpen(media).then((ok) async {
          if (!ok) await opener?.call(media);
        }),
      );
      return;
    }
    _openedM = room.m;
    _fresh = false;
    final now = _now();
    final away = !player.foreground;
    if (away != _awayTold) {
      _awayTold = away;
      client.sendAway(away);
    }
    if (away) {
      _loadingSince = null;
      return;
    }
    _checkAsleep(room, player);
    final looking = _checkCut(room, player, now);
    if (_cutDone && matching) {
      matching = false;
      notifyListeners();
    }
    final raw = player.local;
    final here = _position.read(raw, now);
    if (here == null) {
      // Whatever it is at, it plays or stands as the room does.
      final quiet = _quietUntil;
      if (raw.playing != room.running &&
          !raw.loading &&
          (quiet == null || !now.isBefore(quiet))) {
        _tell(player, room.running, now);
      }
      return;
    }
    final local = raw.at(here);
    final ready = room.me?.ready ?? false;
    if (kPartyDebug) _debugCommands(player);

    if (local.loading) {
      _loadingSince ??= now;
      if (ready &&
          !looking &&
          !_waitTold &&
          room.playing &&
          now.difference(_loadingSince!) >= patience &&
          !room.waiting.contains(room.you)) {
        _waitTold = true;
        client.sendWait();
      }
    } else {
      _loadingSince = null;
      _waitTold = false;
    }
    final quiet = _quietUntil;
    if (quiet != null && now.isBefore(quiet)) return;

    final target = math.max(0.0, room.positionAt(client.serverNow) + shift);
    if (kPartyDebug) {
      partyDebug(
        'room m${room.m} run ${room.running} at ${target.toStringAsFixed(2)} '
        'wait ${room.waiting} | here ${local.position.toStringAsFixed(2)} '
        'playing ${local.playing} loading ${local.loading} '
        'seeking ${local.seeking} ended ${local.ended} x${local.speed} '
        'ready $ready drift ${(local.position - target).toStringAsFixed(2)}',
      );
    }
    // The host's player is what the party goes by: the clock is set by it, and
    // not it by the clock, or each hiccup would end in a jump.
    if (room.isHost &&
        ready &&
        room.running &&
        local.playing &&
        !local.loading &&
        !local.seeking &&
        !local.ended &&
        (local.position - target).abs() > PartyFollow.off &&
        (local.position - target).abs() <= PartyFollow.longest) {
      final told = _clockAt;
      if (told == null || now.difference(told) >= const Duration(seconds: 3)) {
        _clockAt = now;
        _say(local.position, true);
      }
      if (local.speed != 1) unawaited(player.partySpeed(1));
      return;
    }
    final step = _follow.step(
      local,
      target: target,
      running: room.running,
      now: now,
    );
    if (kPartyDebug && step != PartyStep.none) partyDebug('-> $step');
    if (step.speed case final speed?) unawaited(player.partySpeed(speed));
    if (step.seekTo case final to?) {
      _toldSeek = to;
      _position.forget();
      unawaited(player.partySeek(to < 0 ? 0 : to));
    }
    if (step.play case final play?) _tell(player, play, now);
    // Showing, and close enough to start with the rest.
    if (!local.loading &&
        !local.seeking &&
        step.seekTo == null &&
        !looking &&
        (local.position - target).abs() < PartyFollow.far &&
        (!ready || room.waiting.contains(room.you))) {
      client.sendReady();
    }
  }
}
