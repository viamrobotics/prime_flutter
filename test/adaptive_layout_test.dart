import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prime_flutter/prime_flutter.dart';

const List<NavigationBarItemData> items = [
  NavigationBarItemData(icon: PrimeIcons.domain, label: Text('Locations')),
  NavigationBarItemData(icon: PrimeIcons.alertOutline, selectedIcon: PrimeIcons.alert, label: Text('Alerts')),
];

void resize(WidgetTester tester, double width, {double height = 800}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
}

void ignoreIndex(int index) {}

class Counter extends StatefulWidget {
  final String name;

  const Counter(this.name, {super.key});

  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => setState(() => _count++),
    child: Center(child: Text('${widget.name} $_count')),
  );
}

void main() {
  test('WindowSizeClass.fromWidth splits at 600 and 840', () {
    expect(WindowSizeClass.fromWidth(0), WindowSizeClass.compact);
    expect(WindowSizeClass.fromWidth(599), WindowSizeClass.compact);
    expect(WindowSizeClass.fromWidth(599.9), WindowSizeClass.compact);
    expect(WindowSizeClass.fromWidth(600), WindowSizeClass.medium);
    expect(WindowSizeClass.fromWidth(839), WindowSizeClass.medium);
    expect(WindowSizeClass.fromWidth(840), WindowSizeClass.expanded);
  });

  testWidgets('WindowSizeClass.of follows the window width, whatever its orientation', (tester) async {
    resize(tester, 700, height: 400);
    await tester.pumpWidget(PrimeApp(home: Builder(builder: (context) => Text(WindowSizeClass.of(context).name))));
    expect(find.text('medium'), findsOneWidget);

    resize(tester, 500, height: 400);
    await tester.pump();
    expect(find.text('compact'), findsOneWidget);
  });

  group('NavigationRail', () {
    Widget host({
      int selectedIndex = 0,
      ValueChanged<int> onSelected = ignoreIndex,
      List<NavigationBarItemData> destinations = items,
      double? width,
      EdgeInsets? safeArea,
    }) => PrimeApp(
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(padding: safeArea),
          child: Align(
            alignment: Alignment.topLeft,
            child: NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelected,
              items: destinations,
              leading: const Text('leading'),
              trailing: const Text('trailing'),
              width: width,
            ),
          ),
        ),
      ),
    );

    testWidgets('stacks the destinations between leading and trailing', (tester) async {
      await tester.pumpWidget(host());
      final tops = [
        for (final text in ['leading', 'Locations', 'Alerts', 'trailing']) tester.getTopLeft(find.text(text)).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(find.byIcon(PrimeIcons.domain), findsOneWidget);
    });

    testWidgets('reports taps anywhere on a destination of at least 44', (tester) async {
      final taps = <int>[];
      await tester.pumpWidget(
        host(
          onSelected: taps.add,
          destinations: const [
            ...items,
            NavigationBarItemData(icon: PrimeIcons.menu),
          ],
        ),
      );
      await tester.tap(find.text('Alerts'));
      await tester.tap(find.text('Locations'));
      expect(taps, [1, 0]);

      final unlabeled = find.ancestor(of: find.byIcon(PrimeIcons.menu), matching: find.byType(GestureDetector)).first;
      expect(tester.getSize(unlabeled).height, greaterThanOrEqualTo(44));
      await tester.tapAt(tester.getTopLeft(unlabeled) + const Offset(1, 1));
      expect(taps, [1, 0, 2]);
    });

    testWidgets('marks the selected destination', (tester) async {
      await tester.pumpWidget(host(selectedIndex: 1));
      final colors = PrimeColorScheme.light();

      Color? fillOf(String label) {
        final container = tester.widget<Container>(find.ancestor(of: find.text(label), matching: find.byType(Container)).first);
        return (container.decoration! as BoxDecoration).color;
      }

      TextStyle styleOf(String label) => DefaultTextStyle.of(tester.element(find.text(label))).style;

      expect(find.byIcon(PrimeIcons.alert), findsOneWidget);
      expect(find.byIcon(PrimeIcons.alertOutline), findsNothing);
      expect(fillOf('Alerts'), colors.surfaceHighlight);
      expect(fillOf('Locations'), isNull);
      expect(styleOf('Alerts').color, colors.textPrimary);
      expect(styleOf('Locations').color, colors.textSecondary);
    });

    testWidgets('is 72 wide, 88 in an expanded window, or the given width', (tester) async {
      resize(tester, 839);
      await tester.pumpWidget(host());
      expect(tester.getSize(find.byType(NavigationRail)).width, 72);

      resize(tester, 840);
      await tester.pump();
      expect(tester.getSize(find.byType(NavigationRail)).width, 88);

      await tester.pumpWidget(host(width: 100));
      expect(tester.getSize(find.byType(NavigationRail)).width, 100);
    });

    testWidgets('pads itself by the safe area', (tester) async {
      resize(tester, 700);
      await tester.pumpWidget(host(safeArea: const EdgeInsets.fromLTRB(40, 20, 0, 30)));
      expect(tester.getSize(find.byType(NavigationRail)), const Size(112, 800));
      expect(tester.getTopLeft(find.text('leading')).dy, greaterThanOrEqualTo(20));
      expect(tester.getTopLeft(find.text('Locations')).dx, greaterThanOrEqualTo(40));
      expect(tester.getBottomLeft(find.text('trailing')).dy, lessThanOrEqualTo(770));
    });

    testWidgets('scrolls destinations that do not fit', (tester) async {
      resize(tester, 700, height: 160);
      final taps = <int>[];
      await tester.pumpWidget(host(onSelected: taps.add));
      await tester.ensureVisible(find.text('Alerts'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Alerts'));
      expect(taps, [1]);
    });

    testWidgets('exposes the same semantics as NavigationBar', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(host());
      final rail = tester.getSemantics(find.text('Alerts')).getSemanticsData();
      await tester.pumpWidget(
        const PrimeApp(
          home: Align(
            child: NavigationBar(selectedIndex: 0, onDestinationSelected: ignoreIndex, items: items),
          ),
        ),
      );
      final bar = tester.getSemantics(find.text('Alerts')).getSemanticsData();
      expect(rail.label, bar.label);
      expect(rail.actions, bar.actions);
      expect(rail.flagsCollection, bar.flagsCollection);
      semantics.dispose();
    });
  });

  group('AdaptiveScaffold', () {
    const scaffold = PrimeApp(
      home: AdaptiveScaffold(
        items: items,
        selectedIndex: 0,
        onDestinationSelected: ignoreIndex,
        appBar: AppBar(title: Text('title')),
        railLeading: Text('leading'),
        railTrailing: Text('trailing'),
        floatingActionButton: Text('fab'),
        body: Counter('body'),
      ),
    );

    testWidgets('shows the bar in a compact window and the rail in wider ones', (tester) async {
      resize(tester, 599);
      await tester.pumpWidget(scaffold);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.text('leading'), findsNothing);

      for (final width in [600.0, 840.0]) {
        resize(tester, width);
        await tester.pump();
        expect(find.byType(NavigationBar), findsNothing);
        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.text('leading'), findsOneWidget);
        expect(find.text('trailing'), findsOneWidget);
        expect(find.text('fab'), findsOneWidget);
        final railWidth = tester.getSize(find.byType(NavigationRail)).width;
        expect(tester.getTopLeft(find.byType(AppBar)), Offset(railWidth, 0));
        expect(tester.getTopLeft(find.byType(Counter)).dx, railWidth);
      }
    });

    testWidgets('keeps the body state across size classes', (tester) async {
      resize(tester, 500);
      await tester.pumpWidget(scaffold);
      await tester.tap(find.text('body 0'));

      for (final width in [700.0, 1000.0, 500.0]) {
        resize(tester, width);
        await tester.pump();
        expect(find.text('body 1'), findsOneWidget);
      }
    });

    testWidgets('insets for a left safe area once', (tester) async {
      resize(tester, 900);
      tester.view.padding = const FakeViewPadding(left: 50);
      await tester.pumpWidget(scaffold);
      expect(tester.getSize(find.byType(NavigationRail)).width, 138);
      expect(tester.getTopLeft(find.byType(Counter)).dx, 138);
    });
  });

  group('ListDetailScaffold', () {
    Widget host({Widget? detail, Widget? emptyDetail}) => PrimeApp(
      home: ListDetailScaffold(list: const Counter('list'), detail: detail, emptyDetail: emptyDetail),
    );

    testWidgets('shows one pane below expanded', (tester) async {
      for (final width in [500.0, 839.0]) {
        resize(tester, width);
        await tester.pumpWidget(host(emptyDetail: const Text('empty')));
        expect(find.text('list 0'), findsOneWidget);
        expect(find.text('empty'), findsNothing);
        expect(tester.getSize(find.byType(Counter)).width, width);

        await tester.pumpWidget(host(detail: const SizedBox.expand(child: Text('detail'))));
        expect(find.text('list 0'), findsNothing);
        expect(tester.getSize(find.byType(SizedBox).last).width, width);
        expect(find.text('detail'), findsOneWidget);
      }
    });

    testWidgets('shows both panes when expanded', (tester) async {
      resize(tester, 840);
      await tester.pumpWidget(host(emptyDetail: const Text('empty')));
      expect(tester.getSize(find.byType(Counter)), const Size(320, 800));
      expect(tester.getTopLeft(find.text('empty')).dx, 321);

      await tester.pumpWidget(host(detail: const Text('detail'), emptyDetail: const Text('empty')));
      expect(find.text('list 0'), findsOneWidget);
      expect(find.text('empty'), findsNothing);
      expect(tester.getRect(find.text('detail')), const Rect.fromLTRB(321, 0, 840, 800));
    });

    testWidgets('keeps the state of both panes across size classes', (tester) async {
      resize(tester, 1000);
      await tester.pumpWidget(host(detail: const Counter('detail')));
      await tester.tap(find.text('list 0'));
      await tester.tap(find.text('detail 0'));

      resize(tester, 500);
      await tester.pump();
      expect(find.text('list 1'), findsNothing);
      expect(find.text('detail 1'), findsOneWidget);

      await tester.pumpWidget(host());
      expect(find.text('list 1'), findsOneWidget);

      resize(tester, 1000);
      await tester.pump();
      expect(find.text('list 1'), findsOneWidget);
    });
  });

  group('MaxWidthBox', () {
    const child = SizedBox(key: ValueKey('child'), width: double.infinity, height: 50);

    Rect childRect(WidgetTester tester) => tester.getRect(find.byKey(const ValueKey('child')));

    testWidgets('caps the width and centers at the top', (tester) async {
      resize(tester, 1000);
      await tester.pumpWidget(
        const PrimeApp(
          home: Stack(children: [MaxWidthBox(child: child)]),
        ),
      );
      expect(childRect(tester), const Rect.fromLTWH(220, 0, 560, 50));

      await tester.pumpWidget(
        const PrimeApp(
          home: Stack(children: [MaxWidthBox(maxWidth: 400, child: child)]),
        ),
      );
      expect(childRect(tester), const Rect.fromLTWH(300, 0, 400, 50));
    });

    testWidgets('fills a window narrower than the maximum', (tester) async {
      resize(tester, 400);
      await tester.pumpWidget(
        const PrimeApp(
          home: Stack(children: [MaxWidthBox(child: child)]),
        ),
      );
      expect(childRect(tester), const Rect.fromLTWH(0, 0, 400, 50));
    });

    testWidgets('passes a tight height through', (tester) async {
      resize(tester, 1000);
      await tester.pumpWidget(const PrimeApp(home: MaxWidthBox(child: child)));
      expect(childRect(tester), const Rect.fromLTWH(220, 0, 560, 800));
    });

    testWidgets('wraps its child in a scroll view', (tester) async {
      resize(tester, 1000);
      await tester.pumpWidget(
        const PrimeApp(
          home: SingleChildScrollView(child: MaxWidthBox(child: child)),
        ),
      );
      expect(childRect(tester), const Rect.fromLTWH(220, 0, 560, 50));
      expect(tester.getSize(find.byType(MaxWidthBox)).height, 50);
    });
  });
}
