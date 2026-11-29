// Three devices in one room on a real server: `wrangler dev` in party-worker/,
// then PARTY_E2E=http://127.0.0.1:8799 flutter test <this file>
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/features/party/party_client.dart';
import 'package:skystream/features/party/party_follow.dart';
import 'package:skystream/features/party/party_room.dart';
import 'package:skystream/features/party/party_session.dart';

PartyMedia _ep(int n) => PartyMedia(
  title: 'Show',
  source: 'S',
  itemUrl: 'https://x.test/s',
  videoUrl: 'cs3data:$n',
  episode: n,
);

/// A player that loads for a while after opening and seeking, plays at its
/// speed, and tells its session what it does, as the screen does.
class _Sim implements PartyPlayer {
  _Sim(this.session, {this.load = const Duration(milliseconds: 400)}) {
    session.attach(this);
  }
  final PartySession session;
  final Duration load;
  PartyMedia? _media;
  double _at = 0;
  DateTime _since = DateTime.now();
  bool _playing = true;
  double _speed = 1;
  DateTime _readyAt = DateTime.now();
  int jumps = 0;

  bool get loading => DateTime.now().isBefore(_readyAt);
  double get position {
    final from = _since.isAfter(_readyAt) ? _since : _readyAt;
    final ran = DateTime.now().difference(from).inMilliseconds / 1000;
    return _playing && ran > 0 ? _at + ran * _speed : _at;
  }

  void _mark() {
    _at = position;
    _since = DateTime.now();
  }

  void stall(Duration d) {
    _mark();
    _readyAt = DateTime.now().add(d);
  }

  void start(PartyMedia m) {
    _media = m;
    _at = 0;
    _since = DateTime.now();
    _readyAt = DateTime.now().add(load);
    session.mediaChanged();
  }

  void userPause() {
    _mark();
    _playing = false;
    session.playingChanged(false);
  }

  void userPlay() {
    _mark();
    _playing = true;
    session.playingChanged(true);
  }

  void userSeek(double to) {
    partySeek(to);
    session.seekBegan(to);
  }

  @override
  PartyMedia? get media => _media;
  @override
  PartyCut? get cut => null;
  @override
  Future<bool> partyTry(PartyCut wanted) async => false;
  @override
  bool get foreground => true;
  @override
  PartyLocal get local => PartyLocal(
    position: position,
    playing: _playing,
    loading: loading,
    speed: _speed,
  );
  @override
  Future<void> partyPlay() async {
    _mark();
    _playing = true;
    session.playingChanged(true);
  }

  @override
  Future<void> partyPause() async {
    _mark();
    _playing = false;
    session.playingChanged(false);
  }

  @override
  Future<void> partySeek(double s) async {
    jumps++;
    _at = s;
    _since = DateTime.now();
    _readyAt = DateTime.now().add(load);
    session.seekBegan(s);
  }

  @override
  Future<void> partySpeed(double s) async {
    _mark();
    _speed = s;
  }

  @override
  Future<bool> partyOpen(PartyMedia m) async {
    start(m);
    return true;
  }
}

void main() {
  final server = Platform.environment['PARTY_E2E'];
  test(
    'three devices stay in step',
    () async {
      HttpOverrides.global = null;
      final (code, key) = await PartyClient.create(server: server!);
      PartySession join(String name, {String? hostKey}) => PartySession()
        ..enter(
          PartyClient(code: code, name: name, hostKey: hostKey, server: server),
        );
      final a = join('Ann', hostKey: key);
      final pa = _Sim(a)..start(_ep(1));
      pa.session.playingChanged(true);
      _Sim? pb0, pc0;
      Future<void> until(
        bool Function() ok, [
        String why = '',
        int s = 20,
      ]) async {
        final end = DateTime.now().add(Duration(seconds: s));
        while (!ok()) {
          if (DateTime.now().isAfter(end))
            fail(
              '$why: ${pa.position} ${pb0?.position} ${pc0?.position} ${pb0?.local.speed} ${pc0?.local.speed} jumps ${pa.jumps} ${pb0?.jumps} ${pc0?.jumps} room ${a.room?.positionAt(DateTime.now().millisecondsSinceEpoch)}',
            );
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      }

      await until(() => a.room?.media != null, 'the host has the room');
      await until(() => pa.position > 1, 'it plays');
      final b = join('Bob');
      final pb = _Sim(b, load: const Duration(milliseconds: 900));
      final c = join('Cy');
      final pc = _Sim(c, load: const Duration(seconds: 2));
      pb0 = pb;
      pc0 = pc;
      pb.session.playingChanged(true);
      pc.session.playingChanged(true);
      bool together([double by = 1.2]) =>
          (pa.position - pb.position).abs() < by &&
          (pa.position - pc.position).abs() < by;
      await until(
        () => (a.room?.members.where((m) => m.ready).length ?? 0) == 3,
        'all are in',
      );
      await until(together, 'joiners catch up', 40);

      pa.userPause();
      await until(
        () => !pb.local.playing && !pc.local.playing,
        "the host's pause reaches all",
        3,
      );
      await Future<void>.delayed(const Duration(seconds: 2));
      expect(pa.local.playing, isFalse);
      pa.userPlay();
      await until(() => pb.local.playing && pc.local.playing, 'and play', 3);
      await until(together, 'together again', 40);

      pa.userSeek(300);
      await until(
        () => pb.position > 299 && pc.position > 299,
        'a seek reaches all',
      );
      await until(
        () => together() && !pa.loading && !pc.loading,
        'and settles',
      );

      // A guest's own pause is undone.
      pb.userPause();
      await until(() => pb.local.playing, 'a guest may not pause', 3);
      expect(pa.local.playing, isTrue);

      // One stalls: the others stand with it, then all go on.
      final before = pa.position;
      pc.stall(const Duration(seconds: 9));
      await until(() => !pa.local.playing && !pb.local.playing, 'all wait', 7);
      await until(() => pa.local.playing && pb.local.playing, 'all go on', 10);
      expect(pa.position - before, lessThan(9));
      await until(together, 'in step after a stall', 40);

      // The host's next episode.
      pa.start(_ep(2));
      await until(
        () => pb.media?.episode == 2 && pc.media?.episode == 2,
        'the next episode opens everywhere',
      );
      await until(
        () => a.room!.waiting.isEmpty && together() && pa.position > 1,
        'and starts together',
        40,
      );

      // Left running: no jumping about.
      final jumps = pa.jumps + pb.jumps + pc.jumps;
      for (var i = 0; i < 16; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        expect(
          together(1.2),
          isTrue,
          reason: '${pa.position} ${pb.position} ${pc.position}',
        );
      }
      expect(pa.jumps + pb.jumps + pc.jumps, jumps);

      // The host leaves: someone else is host, and it plays on.
      a.leave();
      await until(
        () => (b.room?.isHost ?? false) || (c.room?.isHost ?? false),
        'the host hands over',
        5,
      );
      await until(() => pb.position > 5, 'it plays on');
      b.leave();
      c.leave();
    },
    skip: server == null ? 'needs a server' : false,
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
