import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/shared/focus/row_traversal.dart';

Widget _card(String key, {double w = 160, double h = 220}) => SizedBox(
  width: w,
  height: h,
  child: TextButton(key: ValueKey(key), onPressed: () {}, child: Text(key)),
);

// As wide as a row of three cards: View All sits above the last one, as on Home.
Widget _header(String name) => SizedBox(
  width: 480,
  child: FocusTraversalGroup(
    policy: SectionHeaderTraversalPolicy(),
    child: Row(
      children: [
        Expanded(child: Text(name)),
        TextButton(
          key: ValueKey('$name-viewAll'),
          onPressed: () {},
          child: const Text('View All'),
        ),
      ],
    ),
  ),
);

void main() {
  testWidgets('DOWN steps row to row past headers; UP reaches the header', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1400));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FocusTraversalGroup(
            policy: HomeRowTraversalPolicy(),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header('Continue'),
                  Row(children: [_card('cw1'), _card('cw2'), _card('cw3')]),
                  FocusTraversalGroup(
                    policy: HomeRowPartTraversalPolicy(),
                    child: Row(
                      children: [
                        for (final c in ['chipA', 'chipB', 'chipC', 'chipD'])
                          _card(c, w: 90, h: 40),
                      ],
                    ),
                  ),
                  _header('Trending'),
                  Row(children: [_card('tr1'), _card('tr2'), _card('tr3')]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    Future<String?> focusedKey() async {
      await tester.pumpAndSettle();
      final ctx = FocusManager.instance.primaryFocus?.context;
      if (ctx == null) return null;
      String? found;
      ctx.visitAncestorElements((e) {
        final k = e.widget.key;
        if (k is ValueKey<String>) {
          found = k.value;
          return false;
        }
        return true;
      });
      return found;
    }

    Focus.of(tester.element(find.text('cw2'))).requestFocus();
    expect(await focusedKey(), 'cw2');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    final k1 = await focusedKey();
    expect(
      k1!.startsWith('chip'),
      isTrue,
      reason: 'next row: the chips (their own group), got $k1',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(
      await focusedKey(),
      startsWith('tr'),
      reason: 'past the Trending header to its cards',
    );
    Focus.of(tester.element(find.text('tr2'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    final k2 = await focusedKey();
    expect(
      k2!.startsWith('chip'),
      isTrue,
      reason: 'UP from a middle card: straight to the row above, got $k2',
    );
    Focus.of(tester.element(find.text('tr1'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    final k3 = await focusedKey();
    expect(
      k3!.startsWith('chip'),
      isTrue,
      reason: 'UP from the first card: the row above, got $k3',
    );
    Focus.of(tester.element(find.text('tr3'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(
      await focusedKey(),
      'Trending-viewAll',
      reason: 'UP from the card under View All: View All',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    final k4 = await focusedKey();
    expect(
      k4!.startsWith('chip'),
      isTrue,
      reason: 'then the row above, got $k4',
    );
  });
}
