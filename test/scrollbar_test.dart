import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prime_flutter/prime_flutter.dart';

final _light = PrimeColorScheme.light();
final _desktop = TargetPlatformVariant.only(TargetPlatform.macOS);

Widget _app(Widget child, {double cornerRadius = 8}) => PrimeApp(
  theme: PrimeThemeData.light().copyWith(cornerRadius: cornerRadius),
  themeMode: PrimeThemeMode.light,
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 200, height: 300, child: child),
  ),
);

Widget _list(ScrollController controller, {int rows = 30, bool? thumbVisibility = true, bool? trackVisibility}) => Scrollbar(
  controller: controller,
  thumbVisibility: thumbVisibility,
  trackVisibility: trackVisibility,
  child: ListView(
    controller: controller,
    children: [for (var i = 0; i < rows; i++) SizedBox(height: 50, child: Text('Row $i'))],
  ),
);

/// Whether the scrollbar paints a rounded rect of [color] (the thumb, or the track while shown).
PaintPattern _paintsRRect(Color color) => paints..something((method, args) => _isRRect(method, args, color));

bool _isRRect(Symbol method, List<dynamic> args, Color color) =>
    method == #drawRRect && (args[1] as Paint).color.toARGB32() == color.toARGB32();

/// Pumps [widget] and the frames the scrollbar needs to read the scroll metrics and fade in.
Future<void> _show(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(widget);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Finder get _rawScrollbars => find.byWidgetPredicate((w) => w is RawScrollbar);

void main() {
  testWidgets('keeps the thumb visible while the content overflows, and draws none when it fits', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await _show(tester, _app(_list(controller)));
    expect(find.byType(Scrollbar), _paintsRRect(Scrollbar.idleThumbColor(_light)));

    await _show(tester, _app(_list(controller, rows: 3)));
    expect(find.byType(Scrollbar), isNot(paints..rrect()));
  }, variant: _desktop);

  testWidgets('is 8px wide, 2px from the edge, with the theme radius capped at half its width', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    for (final (themeRadius, expected) in [(8.0, 4.0), (2.0, 2.0)]) {
      await _show(tester, _app(KeyedSubtree(key: UniqueKey(), child: _list(controller)), cornerRadius: themeRadius));
      expect(
        find.byType(Scrollbar),
        paints..something((method, args) {
          if (method != #drawRRect) return false;
          final rrect = args[0] as RRect;
          return rrect.left == 190 && rrect.right == 198 && rrect.top == 2 && rrect.tlRadiusX == expected;
        }),
        reason: 'theme radius $themeRadius',
      );
    }
  }, variant: _desktop);

  testWidgets('darkens and shows its track while hovered, darker still while dragged', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await _show(tester, _app(_list(controller)));
    expect(find.byType(Scrollbar), isNot(_paintsRRect(_light.surfaceHover)));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(100, 100));
    addTearDown(mouse.removePointer);
    await mouse.moveTo(const Offset(194, 20));
    await tester.pump();
    expect(find.byType(Scrollbar), _paintsRRect(_light.surfaceHover)..something((method, args) => _isRRect(method, args, _light.textTertiary)));

    await mouse.down(const Offset(194, 20));
    await tester.pump();
    await mouse.moveBy(const Offset(0, 40));
    await tester.pump();
    expect(find.byType(Scrollbar), _paintsRRect(_light.textSecondary));
    // The thumb moves 40 of the 296px track; the content moves by the same share of its 1500px.
    expect(controller.offset, closeTo(40 * (1500 - 300) / (296 - 296 * 300 / 1500), 1));
    await mouse.up();
    await tester.pump();
    expect(find.byType(Scrollbar), _paintsRRect(_light.textTertiary));

    await mouse.moveTo(const Offset(100, 100));
    await tester.pump();
    expect(find.byType(Scrollbar), _paintsRRect(Scrollbar.idleThumbColor(_light)));
  }, variant: _desktop);

  testWidgets('pages when the track is clicked, and scrolls with the wheel', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await _show(tester, _app(_list(controller)));

    await tester.tapAt(const Offset(194, 250), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(200));

    final before = controller.offset;
    await tester.sendEventToBinding(const PointerScrollEvent(position: Offset(100, 100), scrollDelta: Offset(0, 100)));
    await tester.pumpAndSettle();
    expect(controller.offset, before + 100);
  }, variant: _desktop);

  testWidgets('shows the track when asked, without hover', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await _show(tester, _app(_list(controller, trackVisibility: true)));
    expect(find.byType(Scrollbar), _paintsRRect(_light.surfaceHover)..something((method, args) => _isRRect(method, args, Scrollbar.idleThumbColor(_light))));
  }, variant: _desktop);

  testWidgets('replaces the scroll behavior scrollbar of its own view only', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_app(ListView(children: [for (var i = 0; i < 30; i++) SizedBox(height: 50, child: Text('Row $i'))])));
    expect(_rawScrollbars, findsOneWidget, reason: 'the scroll behavior adds one on desktop');

    await tester.pumpWidget(_app(_list(controller)));
    expect(_rawScrollbars, findsOneWidget, reason: 'the explicit one, no second from the scroll behavior');

    await tester.pumpWidget(
      _app(
        Scrollbar(
          child: ListView(
            children: [
              SizedBox(
                height: 120,
                child: ListView(children: [for (var i = 0; i < 10; i++) SizedBox(height: 50, child: Text('Inner $i'))]),
              ),
              for (var i = 0; i < 30; i++) SizedBox(height: 50, child: Text('Row $i')),
            ],
          ),
        ),
      ),
    );
    expect(_rawScrollbars, findsNWidgets(2), reason: 'a nested list still gets its own');
  }, variant: _desktop);

  testWidgets('on touch platforms is 4px and leaves drags to the content', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await _show(tester, _app(_list(controller)));
    expect(
      find.byType(Scrollbar),
      paints..something((method, args) => method == #drawRRect && (args[0] as RRect).width == 4 && (args[0] as RRect).right == 198),
    );

    // A drag up from the thumb scrolls the content; a grabbed thumb at the top could not move up.
    await tester.dragFrom(const Offset(196, 40), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
  }, variant: TargetPlatformVariant.mobile());
}
