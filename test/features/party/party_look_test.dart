// The party's panels at the sizes they are used in: nothing overflows, and
// with PARTY_SHOTS set to a folder, a picture of each.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skystream/core/providers/device_info_provider.dart';
import 'package:skystream/features/party/party_chat.dart';
import 'package:skystream/features/party/party_chat_panel.dart';
import 'package:skystream/features/party/party_client.dart';
import 'package:skystream/features/party/party_dialog.dart';
import 'package:skystream/features/party/party_lobby.dart';
import 'package:skystream/features/party/party_room.dart';
import 'package:skystream/features/party/party_session.dart';
import 'package:skystream/features/party/party_surface.dart';
import 'package:skystream/features/player/presentation/vlc/player_startup_view.dart';
import 'package:skystream/l10n/generated/app_localizations.dart';

final _shots = Platform.environment['PARTY_SHOTS'];

class _Client extends PartyClient {
  _Client() : super(code: 'PARTY2', name: 'Me');
  final reacted = <String>[];
  @override
  Future<void> open() async {}
  @override
  void leave() {}
  @override
  void react(String emoji) => reacted.add(emoji);
}

const _media = PartyMedia(
  title: 'Good Boy',
  source: 'S',
  itemUrl: 'https://x.test/',
  videoUrl: 'cs3data:1',
  episode: 1,
);

PartyRoom _room({PartyCut? cut, String host = 'me'}) => PartyRoom(
  you: 'me',
  host: host,
  media: _media,
  cut: cut,
  playing: true,
  members: const [
    PartyMember(id: 'me', name: 'Sam', avatar: 22, ready: true),
    PartyMember(id: 'ann', name: 'Ann', avatar: 18, ready: true),
    PartyMember(id: 'bob', name: 'Bob with a rather long name', avatar: 26),
    PartyMember(id: 'cy', name: 'Cy', avatar: 30, away: true),
    PartyMember(id: 'di', name: 'Di', avatar: 34, ready: true),
  ],
);

const _said = [
  ('ann', 'Ann', 18, 'ready?'),
  ('me', 'Sam', 22, 'go go go'),
  ('bob', 'Bob', 26, 'wait what just happened'),
  ('bob', 'Bob', 26, 'rewind a bit please, I missed the part with the phone'),
  ('me', 'Sam', 22, 'no spoilers 😂'),
  ('ann', 'Ann', 18, 'this scene is so good'),
];

void main() {
  final session = PartySession.instance;
  late _Client client;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PartyChatStyle.current.value = const PartyChatStyle();
    client = _Client();
    session.enter(client);
    client.room.value = _room();
  });
  tearDown(() => session.leave());

  Future<void> fonts(WidgetTester tester) => tester.runAsync(() async {
    Future<ByteData> f(String p) async =>
        ByteData.sublistView(File(p).readAsBytesSync());
    await (FontLoader('Outfit')
          ..addFont(f('assets/fonts/Outfit-Regular.ttf'))
          ..addFont(f('assets/fonts/Outfit-SemiBold.ttf')))
        .load();
    await (FontLoader(
      'Emoji',
    )..addFont(f('/System/Library/Fonts/Apple Color Emoji.ttc'))).load();
    final sdk = Platform.environment['FLUTTER_ROOT'];
    await (FontLoader('MaterialIcons')..addFont(
          f(
            '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
          ),
        ))
        .load();
  });

  Future<void> show(
    WidgetTester tester,
    String name,
    Size size,
    Widget child, {
    bool tv = false,
  }) async {
    if (_shots != null) await fonts(tester);
    tester.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            deviceProfileProvider.overrideWith(
              (ref) async => DeviceProfile(isTv: tv),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorSchemeSeed: const Color(0xFF3B82F6),
              fontFamily: _shots == null ? null : 'Outfit',
              fontFamilyFallback: const ['Emoji'],
            ),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              // As over the player: the drawer makes its own room.
              resizeToAvoidBottomInset: false,
              body: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF6B4A36), Color(0xFF24506E)],
                  ),
                ),
                child: SizedBox.expand(child: child),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    if (_shots == null) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 600)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() async {
      final image =
          await (key.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 1.5);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_shots/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  void chat() => client.chatLog.value = [
    for (final (i, (from, name, avatar, text)) in _said.indexed)
      PartyChat(n: i, from: from, name: name, avatar: avatar, text: text),
  ];

  const sizes = {
    'desktop': Size(1100, 640),
    'phone': Size(390, 780),
    'sideways': Size(780, 360),
    'tv': Size(960, 540),
  };

  for (final MapEntry(key: where, value: size) in sizes.entries) {
    final tv = where == 'tv';
    testWidgets('chat, $where', (tester) async {
      chat();
      await show(
        tester,
        'chat-$where',
        size,
        PartyDrawer(
          isTv: tv,
          child: PartyChatPanel(isTv: tv),
        ),
        tv: tv,
      );
      await tester.tap(find.text(kPartyReactions[2]));
      expect(client.reacted, [kPartyReactions[2]]);
    });
    testWidgets('party, $where', (tester) async {
      client.room.value = _room(
        host: 'ann',
        cut: const PartyCut(stream: 'K', length: 2681),
      );
      session.otherCut = const PartyCut(stream: 'C', length: 2750);
      await show(
        tester,
        'party-$where',
        size,
        PartyDrawer(isTv: tv, child: const PartyPanel(canStart: true)),
        tv: tv,
      );
    });
    testWidgets('loading, $where', (tester) async {
      await show(
        tester,
        'loading-$where',
        size,
        PlayerStartupView(
          title: 'Good Boy',
          episodeLine: 'S1 E1 · Episode 1',
          sourceName: 'KissCloud · 720p',
          attempt: const (index: 1, total: 3),
          rows: const [],
          isTv: tv,
          party: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: PartyJoining(room: _room(host: 'ann')),
          ),
          onPick: (_) {},
          onBack: () {},
        ),
        tv: tv,
      );
      expect(
        find.text('with Ann, Bob with a rather long name, Cy and 1 more'),
        findsOneWidget,
      );
    });
  }

  testWidgets('the host, with messages over the video', (tester) async {
    chat();
    await show(
      tester,
      'host',
      sizes['desktop']!,
      const Stack(
        children: [
          Positioned.fill(child: PartyOverlay()),
          Positioned.fill(
            child: PartyDrawer(child: PartyPanel(canStart: true)),
          ),
        ],
      ),
    );
    expect(find.text('Everyone can control playback'), findsOneWidget);
  });

  for (final lobby in PartyLobby.values) {
    testWidgets('away from the player: ${lobby.name}', (tester) async {
      await show(
        tester,
        'lobby-${lobby.name}',
        sizes['phone']!,
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 92),
            child: PartyLobbyPill(lobby: lobby),
          ),
        ),
      );
      expect(find.text('Watch party'), findsOneWidget);
    });
  }

  testWidgets('the host starts the title from its page', (tester) async {
    var played = 0;
    client.room.value = const PartyRoom(
      you: 'me',
      host: 'me',
      members: [PartyMember(id: 'me', name: 'Sam', avatar: 22)],
    );
    await show(
      tester,
      'lobby-host',
      sizes['phone']!,
      Builder(
        builder: (context) => Center(
          child: FilledButton(
            onPressed: () => showPartyDialog(context, onPlay: () => played++),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start watching'));
    await tester.pumpAndSettle();
    expect(played, 1);
    expect(find.text('Start watching'), findsNothing);
  });

  for (final MapEntry(key: where, value: size) in const {
    'sideways': Size(800, 360),
    'upright': Size(390, 780),
    'tablet': Size(1280, 800),
  }.entries) {
    testWidgets('a keyboard comes and goes, $where, and the box keeps it', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(tester.view.resetViewInsets);
      chat();
      await show(
        tester,
        'chat-keyboard-off-$where',
        size,
        const PartyDrawer(child: PartyChatPanel()),
      );
      expect(tester.testTextInput.isVisible, isFalse, reason: 'not by itself');
      await tester.tap(find.byType(TextField));
      await tester.pump();
      final box = tester.state(find.byType(EditableText));
      // Sliding up, then down, then up: the box is the same one throughout.
      for (final up in [40.0, 120.0, 220.0, 100.0, 0.0, 220.0]) {
        tester.view.viewInsets = FakeViewPadding(bottom: up * 2);
        await tester.pump(const Duration(milliseconds: 60));
        expect(tester.takeException(), isNull);
        expect(tester.state(find.byType(EditableText)), same(box));
        expect(tester.testTextInput.isVisible, isTrue, reason: 'at $up');
        final rect = tester.getRect(find.byType(TextField));
        expect(rect.bottom, lessThanOrEqualTo(size.height - up));
        expect(
          rect.bottom,
          greaterThan(size.height - up - 20),
          reason: 'on it',
        );
        expect(rect.top, greaterThanOrEqualTo(0));
      }
      await tester.enterText(find.byType(TextField), 'hello');
      await tester.pump();
      if (_shots != null) {
        await show(
          tester,
          'chat-keyboard-$where',
          size,
          const PartyDrawer(child: PartyChatPanel()),
        );
      }
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('empty chat, then its settings', (tester) async {
    await show(
      tester,
      'chat-empty',
      sizes['desktop']!,
      const PartyDrawer(child: PartyChatPanel()),
    );
    expect(find.text('No messages yet. Say hi!'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Large'));
    expect(PartyChatStyle.current.value.size, BulletSize.large);
    await tester.tap(find.byIcon(Icons.chat_bubble_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('the settings', (tester) async {
    await show(
      tester,
      'settings',
      sizes['desktop']!,
      const PartyDrawer(child: PartyChatSettings()),
    );
  });

  testWidgets('a remote reaches the messages and leaves them', (tester) async {
    client.chatLog.value = [
      for (var i = 0; i < 40; i++)
        PartyChat(n: i, from: 'ann', name: 'Ann', text: 'message $i'),
    ];
    await show(
      tester,
      'chat-tv-long',
      sizes['tv']!,
      const PartyDrawer(isTv: true, child: PartyChatPanel(isTv: true)),
      tv: true,
    );
    await tester.pumpAndSettle();
    bool inList() =>
        FocusManager.instance.primaryFocus?.debugLabel == 'party-chat-list';
    for (var i = 0; i < 4 && !inList(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
    }
    expect(inList(), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(find.text('message 39'), findsNothing);
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
    }
    expect(inList(), isFalse);
  });
}
