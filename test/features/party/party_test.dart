// A watch party on this device: what the room says, what the player does about
// it, and what the viewer does that the room must hear.
import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/features/party/party_client.dart';
import 'package:skystream/features/party/party_follow.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skystream/features/party/party_memory.dart';
import 'package:skystream/features/party/party_room.dart';
import 'package:skystream/features/party/party_session.dart';

const _ep1 = PartyMedia(
  title: 'Good Boy (2026)',
  source: 'Kisskh Asia',
  itemUrl: 'https://x.test/good-boy',
  videoUrl: 'cs3data:1',
  season: 1,
  episode: 1,
);
const _ep2 = PartyMedia(
  title: 'Good Boy',
  source: 'MyAsianTV',
  itemUrl: 'https://y.test/gb',
  videoUrl: 'cs3data:2',
  episode: 2,
);

class _Client extends PartyClient {
  _Client() : super(code: 'ABCDEF', name: 'Me');
  final sent = <String>[];
  int clock = 0;

  @override
  int get serverNow => clock;
  @override
  Future<void> open() async {}
  @override
  void leave() => sent.add('bye');
  @override
  void sendState({required double position, required bool playing}) =>
      sent.add('state $playing ${position.toStringAsFixed(1)}');
  @override
  void sendMedia(PartyMedia media, {double position = 0, bool ready = false}) =>
      sent.add('media ${media.key} $ready');
  @override
  void sendCut(PartyCut c) => sent.add('cut ${c.stream} ${c.length}');
  @override
  void sendReady() => sent.add('ready');
  @override
  void sendWait() => sent.add('wait');
  @override
  void sendAway(bool away) => sent.add('away $away');
  @override
  void sendWatching(bool on) => sent.add('watching $on');
  List<String> take() {
    final out = [...sent];
    sent.clear();
    return out;
  }
}

class _Player implements PartyPlayer {
  @override
  PartyMedia? media = _ep1;
  @override
  bool foreground = true;
  double position = 0;
  bool playing = true;
  bool loading = false;
  double speed = 1;
  final did = <String>[];
  bool canOpen = true;
  @override
  PartyCut? cut;

  /// The other links there are, tried in turn.
  List<PartyCut> links = [];
  @override
  Future<bool> partyTry(PartyCut wanted) async {
    did.add('try ${wanted.stream}');
    if (links.isEmpty) return false;
    cut = links.removeAt(0);
    return true;
  }

  @override
  PartyLocal get local => PartyLocal(
    position: position,
    playing: playing,
    loading: loading,
    speed: speed,
  );
  @override
  Future<void> partyPlay() async {
    did.add('play');
    playing = true;
  }

  @override
  Future<void> partyPause() async {
    did.add('pause');
    playing = false;
  }

  @override
  Future<void> partySeek(double seconds) async {
    did.add('seek ${seconds.toStringAsFixed(1)}');
    position = seconds;
  }

  @override
  Future<void> partySpeed(double s) async {
    did.add('speed $s');
    speed = s;
  }

  @override
  Future<bool> partyOpen(PartyMedia m) async {
    did.add('open ${m.key}');
    return canOpen;
  }

  List<String> take() {
    final out = [...did];
    did.clear();
    return out;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('the memory of a party', () {
    test('lasts as long as a room can', () async {
      final at = DateTime(2026);
      await PartyMemory(
        code: 'ABCDEF',
        secret: 's',
        hostKey: 'k',
        at: at,
      ).keep();
      final back = await PartyMemory.recall(
        now: at.add(const Duration(hours: 11)),
      );
      expect((back!.code, back.secret, back.hostKey), ('ABCDEF', 's', 'k'));
      expect(
        await PartyMemory.recall(now: at.add(const Duration(hours: 12))),
        isNull,
      );
      expect(await PartyMemory.recall(now: at), isNull);
    });

    test('goes with leaving, and not with losing the connection', () async {
      final session = PartySession()..enter(_Client());
      await pumpEventQueue();
      expect(await PartyMemory.recall(), isNotNull);
      session.leave(forget: false);
      await pumpEventQueue();
      expect(await PartyMemory.recall(), isNotNull);
      session
        ..enter(_Client())
        ..leave();
      await pumpEventQueue();
      expect(await PartyMemory.recall(), isNull);
    });
  });

  group('the room', () {
    test('counts on while it runs, and stands while anyone loads', () {
      const r = PartyRoom(you: 'a', playing: true, position: 10, at: 1000);
      expect(r.positionAt(3500), 12.5);
      const held = PartyRoom(
        you: 'a',
        playing: true,
        position: 10,
        at: 1000,
        waiting: {'b'},
      );
      expect(held.positionAt(3500), 10);
    });

    test('is one title on every source', () {
      expect(_ep1.key, _ep2.key.replaceFirst('x2', 'x1'));
      expect(PartyMedia.fromJson(_ep1.toJson())!.key, _ep1.key);
      expect(_ep1.key, isNot(_ep2.key));
    });

    test('never names a file on this device', () {
      for (final url in [
        '/etc/passwd',
        'file:///x',
        r'C:\x',
        'content://x',
        'magnet:?xt=1',
      ]) {
        expect(
          PartyMedia.fromJson({..._ep1.toJson(), 'videoUrl': url}),
          isNull,
          reason: url,
        );
      }
      expect(PartyMedia.fromJson({'title': 1}), isNull);
      expect(PartyRoom.fromJson({'t': 'room'}), isNull);
    });
  });

  group('following', () {
    final t0 = DateTime(2026);
    PartyStep at(
      PartyFollow f,
      double position,
      double target, {
      bool running = true,
      bool playing = true,
      double speed = 1,
      int ms = 0,
      bool loading = false,
    }) => f.step(
      PartyLocal(
        position: position,
        playing: playing,
        speed: speed,
        loading: loading,
      ),
      target: target,
      running: running,
      now: t0.add(Duration(milliseconds: ms)),
    );

    test(
      'leaves a small difference, runs down a middling one, jumps a large',
      () {
        final f = PartyFollow();
        expect(at(f, 100.4, 100), PartyStep.none);
        // Once it stays so: one look can be off.
        at(f, 98, 100);
        at(f, 98, 100);
        expect(at(f, 98, 100), const PartyStep(speed: PartyFollow.faster));
        // Until it is close, not only below where it began.
        expect(at(f, 99.6, 100, speed: PartyFollow.faster), PartyStep.none);
        expect(
          at(f, 99.9, 100, speed: PartyFollow.faster),
          const PartyStep(speed: 1),
        );
        at(f, 102, 100);
        at(f, 102, 100);
        expect(at(f, 102, 100), const PartyStep(speed: PartyFollow.slower));
        expect(
          at(f, 200, 100, speed: PartyFollow.slower).seekTo,
          closeTo(100.5, 0.1),
        );
        // Then lets it load there before judging again.
        expect(at(f, 92, 101, ms: 2000).seekTo, isNull);
        expect(at(f, 90, 107, ms: 7000).seekTo, isNotNull);
      },
    );

    test('aims ahead by what a jump costs', () {
      final f = PartyFollow();
      at(f, 0, 100);
      at(f, 100, 100, loading: true, ms: 500);
      at(f, 100, 104, ms: 4000); // It showed after four seconds.
      expect(at(f, 50, 120, ms: 12000).seekTo, greaterThan(121.5));
    });

    test('stands on the same picture while held', () {
      final f = PartyFollow();
      expect(
        at(f, 105, 100, running: false),
        const PartyStep(play: false, seekTo: 100),
      );
      expect(at(f, 100.5, 100, running: false, playing: false), PartyStep.none);
    });

    test('tells a loading player nothing', () {
      expect(at(PartyFollow(), 0, 100, loading: true), PartyStep.none);
    });
  });

  group('where a player is', () {
    final t0 = DateTime(2026);
    PartyLocal at(double p, {bool playing = true, double speed = 1}) =>
        PartyLocal(position: p, playing: playing, speed: speed);
    DateTime ms(int n) => t0.add(Duration(milliseconds: n));

    test('goes on between its reports', () {
      final p = PartyPosition();
      expect(p.read(at(10), ms(0)), 10);
      expect(p.read(at(10), ms(500)), closeTo(10.5, 0.01));
      expect(p.read(at(10), ms(900)), closeTo(10.9, 0.01));
      expect(p.read(at(11), ms(1000)), 11);
      // Not for ever: it may have stopped.
      expect(p.read(at(11), ms(9000)), closeTo(12.5, 0.01));
    });

    test('is not a moment of nonsense, but is a lasting one', () {
      final p = PartyPosition()..read(at(152), ms(0));
      expect(p.read(at(1594), ms(500)), isNull);
      expect(p.read(at(153), ms(1000)), 153);
      expect(p.read(at(900), ms(1500)), isNull);
      expect(p.read(at(901), ms(2000)), isNull);
      expect(p.read(at(901.5), ms(2500)), 901.5);
    });

    test('late reports, and ones that go back a little, change nothing', () {
      final p = PartyPosition()..read(at(10), ms(0));
      expect(p.read(at(10.6), ms(1000)), closeTo(11, 0.01));
      expect(p.read(at(11.57), ms(1500)), closeTo(11.57, 0.1));
      expect(p.read(at(11.54), ms(2000)), closeTo(12, 0.1));
      expect(p.read(at(12.6), ms(2500)), closeTo(12.6, 0.1));
    });

    test('a player that stays behind is behind', () {
      final p = PartyPosition()..read(at(10), ms(0));
      double? said;
      for (var t = 500; t <= 6000; t += 500) {
        said = p.read(at(9.2 + t / 1000), ms(t));
      }
      expect(said, closeTo(15.2, 0.05));
    });

    test('is where it says while paused', () {
      final p = PartyPosition()..read(at(10), ms(0));
      expect(p.read(at(10.4, playing: false), ms(5000)), 10.4);
      expect(p.read(at(10.4, playing: false), ms(9000)), 10.4);
    });
  });

  group('a session', () {
    late _Client client;
    late _Player player;
    late PartySession session;
    late DateTime now;

    void room({
      String host = 'me',
      bool everyone = false,
      bool hostIdle = false,
      bool playing = true,
      double position = 0,
      Set<String> waiting = const {},
      bool ready = true,
      PartyMedia? media = _ep1,
      PartyCut? cut,
      int m = 1,
    }) {
      client.room.value = PartyRoom(
        you: 'me',
        host: host,
        everyone: everyone,
        hostIdle: hostIdle,
        media: media,
        cut: cut,
        m: m,
        playing: playing,
        position: position,
        at: client.clock,
        waiting: waiting,
        members: [
          PartyMember(id: 'me', name: 'Me', ready: ready),
          const PartyMember(id: 'you', name: 'You', ready: true),
        ],
      );
    }

    void pass(int ms) {
      now = now.add(Duration(milliseconds: ms));
      client.clock += ms;
      if (player.playing && !player.loading) player.position += ms / 1000;
      session.step();
    }

    setUp(() {
      now = DateTime(2026);
      client = _Client();
      player = _Player();
      session = PartySession(now: () => now)
        ..enter(client)
        ..attach(player);
    });
    tearDown(() => session.leave());

    test('offers what the host has on', () {
      player.position = 42;
      room(media: null, m: 0);
      expect(client.take(), ['media ${_ep1.key} true']);
      pass(500);
      expect(client.take(), ['media ${_ep1.key} true']);
    });

    test("a party gathered early starts where the host's player does", () {
      player.loading = true;
      room(media: null, m: 0);
      pass(1000);
      expect(client.take(), isEmpty);
      player
        ..loading = false
        ..position = 600;
      pass(500);
      expect(client.take(), ['media ${_ep1.key} true']);
      room(position: 600.5);
      expect(player.take(), isEmpty);
    });

    test("the host's pause and seek go to the room, and aren't undone", () {
      room();
      session.playingChanged(true);
      player.take();
      player.playing = false;
      session.playingChanged(false);
      expect(client.take(), ['state false 0.0']);
      pass(500);
      pass(500);
      expect(player.take(), isEmpty);
      player.position = 60;
      session.seekBegan(60);
      expect(client.take(), ['state false 60.0']);
      pass(1000);
      expect(player.take(), isEmpty);
    });

    test('the host sets the clock rather than jumping to it', () {
      player.position = 100;
      room(position: 100);
      session.playingChanged(true);
      pass(500);
      client.take();
      player.take();
      // A hiccup: the picture stood for four seconds.
      player.position -= 4;
      pass(500);
      pass(500);
      pass(500);
      pass(500);
      expect(player.take(), isEmpty, reason: 'it plays on undisturbed');
      expect(
        client.take().where((m) => m.startsWith('state true 9')),
        hasLength(1),
      );
    });

    test('a guest ahead waits where it is, then goes on', () {
      player.position = 106;
      room(host: 'you', position: 100);
      expect(player.take(), ['pause']);
      for (var i = 0; i < 10; i++) {
        pass(500);
      }
      expect(player.take(), isEmpty, reason: 'nothing is loaded again');
      pass(500);
      pass(500);
      expect(player.take(), ['play']);
      expect(client.take().where((m) => m.startsWith('state')), isEmpty);
    });

    const own = PartyCut(stream: 'KissCloud', length: 2750);
    const other = PartyCut(stream: 'Kisskh', length: 2681);

    test('the host says which version it has once it is sure, and once', () {
      player.cut = other;
      room();
      pass(500);
      expect(client.take(), isEmpty);
      pass(1000);
      expect(client.take(), ['cut Kisskh 2681.0']);
      room(cut: other, position: 1.5);
      pass(5000);
      expect(client.take(), isEmpty);
      player.cut = own;
      pass(500);
      pass(1500);
      expect(client.take(), ['cut KissCloud 2750.0']);
    });

    test("a guest with another version opens the host's", () async {
      player
        ..cut = own
        ..links = [const PartyCut(stream: 'X', length: 100), other];
      room(host: 'you', cut: other, ready: false);
      pass(1500);
      expect(client.take(), isEmpty, reason: 'not ready with the wrong one');
      expect(player.take(), ['try Kisskh']);
      expect(session.matching, isTrue);
      await pumpEventQueue();
      pass(500);
      pass(1500);
      expect(player.take(), ['try Kisskh']);
      await pumpEventQueue();
      pass(500);
      expect(player.take(), isEmpty);
      expect(client.take(), ['ready']);
      expect((session.matching, session.otherCut), (false, null));
    });

    test('without it, a guest goes on with its own and can move it', () async {
      player.cut = own;
      room(host: 'you', everyone: true, cut: other);
      pass(1500);
      await pumpEventQueue();
      pass(500);
      pass(1500);
      expect(player.take(), ['try Kisskh']);
      expect((session.matching, session.otherCut), (false, own));
      pass(5000);
      expect(player.take(), isEmpty, reason: 'looked for once');
      session.setShift(14);
      expect(player.take(), [startsWith('seek 2')]);
      session.seekBegan(player.position); // Its own.
      // What it says is in the room's time.
      player.position = 60;
      session.seekBegan(60);
      expect(client.take(), contains('state true 46.0'));
      room(host: 'you', cut: own);
      pass(500);
      expect((session.otherCut, session.shift), (null, 0));
    });

    test('a guest who left the player can come back to it', () async {
      final opened = <String>[];
      session.opener = (media) async => opened.add(media.key);
      room(host: 'you');
      session.detach(player);
      expect(client.take(), ['watching false'], reason: 'holds no one');
      pass(1000);
      expect(opened, isEmpty, reason: 'left on purpose');
      expect(session.hasPlayer, isFalse);
      session.reopen();
      expect(opened, [_ep1.key]);
      session.notFound(_ep1);
      expect(session.missing, _ep1.key);
      session.reopen();
      expect((session.missing, opened.length), (null, 2));
    });

    test('a moment of the last length is no other version', () {
      player.cut = own;
      room(host: 'you', cut: other);
      pass(1000);
      player.cut = const PartyCut(stream: 'Kisskh', length: 2683);
      pass(500);
      pass(2000);
      expect(player.take(), isEmpty);
    });

    test("a guest's pause is undone, and not said", () {
      room(host: 'you');
      session.playingChanged(true);
      player.playing = false;
      session.playingChanged(false);
      pass(500);
      expect(client.take(), isEmpty);
      expect(player.take(), ['play']);
    });

    test('a guest may while the host is not at the video', () {
      room(host: 'you', hostIdle: true);
      session.playingChanged(true);
      player.playing = false;
      session.playingChanged(false);
      expect(client.take(), ['state false 0.0']);
    });

    test('leaving the player pauses nobody', () {
      room();
      session.playingChanged(true);
      client.take();
      session.detach(player);
      // As the engine stops.
      player.playing = false;
      session.playingChanged(false);
      expect(client.take(), ['watching false']);
      session.attach(player);
      expect(client.take(), ['watching true']);
    });

    test('a guest may, when everyone may', () {
      room(host: 'you', everyone: true);
      session.playingChanged(true);
      player.playing = false;
      session.playingChanged(false);
      expect(client.take(), ['state false 0.0']);
    });

    test("the room's pause and seek reach the player, and aren't echoed", () {
      room();
      session.playingChanged(true);
      room(playing: false, position: 30);
      expect(player.take(), ['seek 30.0', 'pause']);
      session.seekBegan(30);
      session.playingChanged(false);
      expect(client.take(), isEmpty);
    });

    test('a play from where a paused seek went is said, though it loads', () {
      room(playing: false);
      session.playingChanged(false);
      player
        ..playing = false
        ..position = 300;
      session.seekBegan(300);
      expect(client.take(), ['state false 300.0']);
      player
        ..take()
        ..playing = true
        ..loading = true;
      session.playingChanged(true);
      expect(client.take(), ['state true 300.0']);
      pass(1000);
      expect(player.take(), isEmpty);
    });

    test('a stall makes the others wait, and its end starts them', () {
      room();
      pass(1000);
      expect(client.take(), isEmpty);
      player.loading = true;
      pass(500);
      pass(3000);
      expect(client.take(), isEmpty, reason: 'a short one is made up');
      pass(1500);
      expect(client.take(), ['wait']);
      room(waiting: {'me'}, position: 1);
      pass(500);
      expect(client.take(), isEmpty);
      player.loading = false;
      player.position = 1;
      pass(500);
      expect(client.take(), contains('ready'));
    });

    test('a joiner catches up without stopping anyone', () {
      player.loading = true;
      room(host: 'you', position: 500, ready: false);
      pass(5000);
      expect(client.take(), isEmpty);
      player.loading = false;
      pass(500);
      expect(player.take().first, startsWith('seek 50'));
      pass(500);
      expect(client.take(), ['ready']);
    });

    test('a new episode opens once, and no guest goes ahead alone', () {
      room(host: 'you');
      room(host: 'you', media: _ep2, m: 2);
      pass(500);
      expect(player.take(), ['open ${_ep2.key}']);
      player.media = _ep2;
      session.mediaChanged();
      expect(client.take(), isEmpty);
      // Ahead of the host: brought back, not followed.
      room(host: 'you', media: _ep1, m: 3);
      expect(player.take(), ['open ${_ep1.key}']);
      expect(session.followsOnly, isTrue);
    });

    test("the host's next episode goes to the room", () {
      room();
      player.media = _ep2;
      session.mediaChanged();
      expect(client.take(), ['media ${_ep2.key} false']);
      pass(500);
      expect(player.take(), isEmpty);
      expect(client.take(), isEmpty);
      // Lost on the way: said again, not gone back on.
      pass(6000);
      expect(client.take(), ['media ${_ep2.key} false']);
      expect(player.take(), isEmpty);
    });

    test("the host's next title takes the party along, a guest's doesn't", () {
      room();
      client.take();
      session.detach(player);
      session.attach(player..media = _ep2);
      client.take();
      session.step();
      expect(client.take(), ['media ${_ep2.key} true']);
      room(host: 'you', media: _ep2, m: 2);
      session.detach(player);
      session.attach(player..media = _ep1);
      client.take();
      session.step();
      expect(client.take(), isEmpty);
    });

    test('what was opened for the room is on it, whatever it is called', () {
      // The host's list says one thing, the details page another.
      const here = PartyMedia(
        title: 'Good Boy - The Series',
        source: 'Kisskh Asia',
        itemUrl: 'z',
        videoUrl: 'cs3data:1',
        episode: 1,
      );
      player.media = here;
      room(host: 'you', position: 50);
      expect(player.take().first, startsWith('seek 50'));
      player.media = const PartyMedia(
        title: 'GB',
        source: 'Other',
        itemUrl: 'q',
        videoUrl: 'other:1',
      );
      session.openedFor(_ep1, 'other:1');
      room(host: 'you', position: 90, playing: false);
      expect(player.take(), contains('pause'));
    });

    test('another title is opened by the app', () async {
      PartyMedia? opened;
      session.opener = (m) async => opened = m;
      player.canOpen = false;
      room(host: 'you', media: _ep2, m: 2);
      await Future<void>.delayed(Duration.zero);
      expect(opened, _ep2);
    });

    test('in the background it neither follows nor speaks', () {
      room(host: 'you');
      player
        ..foreground = false
        ..playing = false;
      session.playingChanged(true);
      session.playingChanged(false);
      pass(5000);
      expect(player.take(), isEmpty);
      // Only that it is away, and once; its own pause is the system's.
      expect(client.take(), ['away true']);
      player.foreground = true;
      pass(500);
      expect(client.take().first, 'away false');
    });

    test('a long stall is said once', () {
      room(host: 'you');
      player.loading = true;
      for (var i = 0; i < 20; i++) {
        pass(500);
      }
      expect(client.take(), ['wait']);
    });

    PartyMedia ep(int n) => PartyMedia(
      title: 'Good Boy',
      source: 'S',
      itemUrl: 'x',
      videoUrl: 'v$n',
      episode: n,
    );
    void nextEpisode(int n, int m, {String host = 'me'}) {
      player.media = ep(n);
      session.mediaChanged();
      room(host: host, everyone: true, media: ep(n), m: m);
    }

    test('the host is asked after three untouched episodes, then paused', () {
      room(media: ep(1));
      nextEpisode(2, 2);
      nextEpisode(3, 3);
      expect(session.stillWatchingUntil, isNull);
      nextEpisode(4, 4);
      expect(session.stillWatchingUntil, isNotNull);
      client.take();
      pass(59000);
      expect(client.take().where((s) => s.startsWith('state')), isEmpty);
      pass(2000);
      expect(client.take(), contains(startsWith('state false')));
      expect(player.playing, isFalse);
      expect(session.asleep, isTrue);
      session.touched();
      expect(session.asleep, isFalse);
    });

    test('any sign of life starts the count again', () {
      room(media: ep(1));
      nextEpisode(2, 2);
      nextEpisode(3, 3);
      session.touched();
      nextEpisode(4, 4);
      nextEpisode(5, 5);
      expect(session.stillWatchingUntil, isNull);
      nextEpisode(6, 6);
      expect(session.stillWatchingUntil, isNotNull);
      session.touched();
      expect(session.stillWatchingUntil, isNull);
      pass(120000);
      expect(session.asleep, isFalse);
    });

    test('a guest is never asked', () {
      room(host: 'you', everyone: true, media: ep(1));
      for (var n = 2; n < 8; n++) {
        nextEpisode(n, n, host: 'you');
      }
      expect(session.stillWatchingUntil, isNull);
    });

    test('leaving gives the player its speed back', () {
      player.speed = 1.08;
      session.leave();
      expect(player.take(), ['speed 1.0']);
      expect(client.sent, ['bye']);
      expect(session.active, isFalse);
    });
  });
}
