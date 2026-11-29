// Chat in a party: what crosses the picture, where, and what is left of it.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skystream/features/party/party_bullets.dart';
import 'package:skystream/features/party/party_chat.dart';
import 'package:skystream/features/party/party_client.dart';
import 'package:skystream/features/party/party_composer.dart';
import 'package:skystream/features/party/party_room.dart';
import 'package:skystream/features/party/party_session.dart';
import 'package:skystream/l10n/generated/app_localizations.dart';

class _Client extends PartyClient {
  _Client() : super(code: 'ABCDEF', name: 'Me');
  final came = StreamController<PartyChat>.broadcast();
  final sent = <String>[];
  @override
  Stream<PartyChat> get chats => came.stream;
  @override
  Future<void> open() async {}
  @override
  void leave() {}
  @override
  void sendChat(String text) => sent.add(text);

  void say(int n, String text, {String from = 'bob', int avatar = 20}) {
    final chat = PartyChat(
      n: n,
      from: from,
      name: from,
      text: text,
      avatar: avatar,
    );
    chatLog.value = [...chatLog.value, chat];
    came.add(chat);
  }
}

/// Set to a folder to write a picture of the bullets there.
final _shots = Platform.environment['PARTY_SHOTS'];

void main() {
  final session = PartySession.instance;
  late _Client client;

  setUp(() {
    PartyBullets.now = DateTime.now;
    SharedPreferences.setMockInitialValues({});
    PartyChatStyle.current.value = const PartyChatStyle();
    client = _Client();
    session.enter(client);
    client.room.value = const PartyRoom(you: 'me', host: 'me');
  });
  tearDown(() => session.leave());

  /// Messages come in the real zone, outside the test's own time.
  Future<void> heard(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    GlobalKey? key,
    Size size = const Size(900, 500),
  }) async {
    PartyBullets.now = tester.binding.clock.now;
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: 'Outfit',
            fontFamilyFallback: const ['Emoji'],
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(backgroundColor: const Color(0xff334466), body: child),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> end(WidgetTester tester) async {
    session.leave();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
  }

  group('rows', () {
    test('are taken in turn, and free once a message is wholly in', () {
      final rows = BulletRows(2);
      expect(rows.take(0, width: 160, speed: 100), 0);
      expect(rows.take(0, width: 60, speed: 100), 1);
      expect(rows.take(0.5, width: 60, speed: 100), isNull);
      expect(rows.wait(0.5), closeTo(0.5, 0.01));
      expect(rows.take(1.1, width: 60, speed: 100), 1);
      expect(rows.take(2.1, width: 60, speed: 100), 0);
    });
  });

  group('messages over the picture', () {
    testWidgets('cross from right to left, then are gone', (tester) async {
      await pump(tester, const PartyBullets());
      client.say(1, 'hello');
      await heard(tester);
      await tester.pump(const Duration(milliseconds: 100));
      final start = tester.getTopLeft(find.text('hello'));
      expect(start.dx, greaterThan(800));
      await tester.pump(const Duration(seconds: 4));
      expect(
        tester.getTopLeft(find.text('hello')).dx,
        lessThan(start.dx - 300),
      );
      expect(tester.getTopLeft(find.text('hello')).dy, start.dy);
      await tester.pump(const Duration(seconds: 6));
      await tester.pump();
      expect(find.text('hello'), findsNothing);
      await end(tester);
    });

    testWidgets('keep to the top third and never meet', (tester) async {
      await pump(tester, const PartyBullets());
      for (var i = 0; i < 30; i++) {
        client.say(
          i,
          'message number $i, some longer than others ${'x' * (i % 7) * 4}',
        );
      }
      await heard(tester);
      var most = 0;
      for (var t = 0; t < 40; t++) {
        await tester.pump(const Duration(milliseconds: 300));
        final boxes = [
          for (final e in find.textContaining('message').evaluate())
            tester.getRect(find.byWidget(e.widget)),
        ];
        most = math.max(most, boxes.length);
        for (final (i, a) in boxes.indexed) {
          expect(a.bottom, lessThan(500 / 3 + 12));
          for (final b in boxes.skip(i + 1)) {
            expect(a.overlaps(b), isFalse, reason: '$a $b at $t');
          }
        }
      }
      expect(most, greaterThan(5));
      await end(tester);
    });

    testWidgets('are not shown when off, or from someone hidden', (
      tester,
    ) async {
      await pump(tester, const PartyBullets());
      session.mute('bob', on: true);
      client.say(1, 'hidden');
      await heard(tester);
      expect(find.text('hidden'), findsNothing);
      expect(session.chatLog, isEmpty);
      session.mute('bob', on: false);
      expect(session.chatLog.single.text, 'hidden');
      PartyChatStyle.set(const PartyChatStyle(show: false));
      await tester.pump();
      client.say(2, 'off');
      await heard(tester);
      expect(find.text('off'), findsNothing);
      await end(tester);
    });

    testWidgets('leave the picture to be tapped', (tester) async {
      var taps = 0;
      await pump(
        tester,
        Stack(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox.expand(),
            ),
            const Positioned.fill(child: PartyBullets()),
          ],
        ),
      );
      client.say(1, 'in the way');
      await heard(tester);
      await tester.pump(const Duration(seconds: 3));
      await tester.tapAt(tester.getCenter(find.text('in the way')));
      expect(taps, 1);
      await end(tester);
    });
  });

  testWidgets('a message goes by Enter or a phrase, once', (tester) async {
    var closed = 0;
    await pump(tester, PartyComposer(onSent: () => closed++));
    await tester.enterText(find.byType(TextField), '  nice  ');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    await tester.tap(find.text('Haha'));
    await tester.tap(find.byType(IconButton)); // Nothing typed: nothing sent.
    expect(client.sent, ['nice', 'Haha']);
    expect(closed, 2);
    await tester.enterText(find.byType(TextField), 'y' * 500);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text.length,
      kPartyChatLength,
    );
    await end(tester);
  });

  test('the look is kept, and nonsense kept is not believed', () async {
    PartyChatStyle.set(
      const PartyChatStyle(size: BulletSize.large, opacity: 0.4),
    );
    await pumpEventQueue();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('watch_party_chat'), contains('large'));
    expect(PartyChat.fromJson({'n': 1, 'from': 'a', 'x': ''}), isNull);
    expect(PartyChat.fromJson({'n': 'x'}), isNull);
    expect(PartyChat.fromJson(null), isNull);
  });

  testWidgets('a picture', skip: _shots == null, (tester) async {
    await tester.runAsync(() async {
      Future<ByteData> f(String p) async =>
          ByteData.sublistView(File(p).readAsBytesSync());
      await (FontLoader('Outfit')
            ..addFont(f('assets/fonts/Outfit-Regular.ttf'))
            ..addFont(f('assets/fonts/Outfit-SemiBold.ttf')))
          .load();
      await (FontLoader(
        'Emoji',
      )..addFont(f('/System/Library/Fonts/Apple Color Emoji.ttc'))).load();
    });
    final key = GlobalKey();
    await pump(tester, const PartyBullets(), key: key);
    for (final (i, (text, from)) in const [
      ('Haha 😂', 'ann'),
      ('wait what just happened', 'bob'),
      ('this scene is so good', 'me'),
      ('nooo 😭', 'cy'),
      ('Pause please', 'bob'),
      ('I knew it', 'ann'),
    ].indexed) {
      client.say(i, text, from: from, avatar: 20 + i * 2);
      await heard(tester);
      await tester.pump(const Duration(milliseconds: 750));
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(() async {
      final image =
          await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_shots/bullets.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
    await end(tester);
  });
}
