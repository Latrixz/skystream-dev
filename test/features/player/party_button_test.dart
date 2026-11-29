// The watch party button over a playing video, on every kind of device.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/core/domain/entity/multimedia_item.dart';
import 'package:skystream/core/providers/device_info_provider.dart';

import 'vlc_screen_harness.dart';

void main() {
  setUp(installEngineMocks);
  tearDown(removeEngineMocks);

  MultimediaItem item({
    MultimediaContentType type = MultimediaContentType.series,
    String provider = 'Remote',
  }) => MultimediaItem(
    title: 'Show',
    url: 'https://x.test/show',
    posterUrl: '',
    provider: provider,
    contentType: type,
  );

  final devices = {
    'a Windows or Mac window': (
      const DeviceProfile(isDesktopOS: true),
      const Size(1280, 720),
    ),
    'a small window': (
      const DeviceProfile(isDesktopOS: true),
      const Size(900, 600),
    ),
    'a tablet': (const DeviceProfile(isTablet: true), const Size(1280, 800)),
    'a phone': (const DeviceProfile(), const Size(760, 360)),
    'a TV': (const DeviceProfile(isTv: true), const Size(960, 540)),
  };

  for (final MapEntry(key: where, value: (profile, size)) in devices.entries) {
    testWidgets('$where shows it in view', variant: texturePlatform, (
      tester,
    ) async {
      await pumpPlayer(
        tester,
        item: item(),
        profile: profile,
        panelPhysicalSize: size,
      );
      await sendFirstFrame(tester);
      await revealPlayerControls(tester);
      final button = find.byTooltip('Watch party');
      expect(button, findsOneWidget);
      final at = tester.getRect(button);
      expect((Offset.zero & size).contains(at.center), isTrue, reason: '$at');
    });
  }

  testWidgets('what cannot be shared says so', variant: texturePlatform, (
    tester,
  ) async {
    await pumpPlayer(
      tester,
      item: item(type: MultimediaContentType.movie, provider: 'Remote'),
      profile: const DeviceProfile(isDesktopOS: true),
      panelPhysicalSize: const Size(1280, 720),
    );
    await sendFirstFrame(tester);
    await revealPlayerControls(tester);
    await tester.tap(find.byTooltip('Watch party'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining("can't be watched together"), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('a channel has none', variant: texturePlatform, (tester) async {
    await pumpPlayer(
      tester,
      item: item(type: MultimediaContentType.livestream, provider: 'Remote'),
      profile: const DeviceProfile(isDesktopOS: true),
      panelPhysicalSize: const Size(1280, 720),
    );
    await sendFirstFrame(tester);
    await revealPlayerControls(tester);
    expect(find.byTooltip('Watch party'), findsNothing);
  });
}
