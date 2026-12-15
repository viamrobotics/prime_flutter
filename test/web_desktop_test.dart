import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prime_flutter/prime_flutter.dart';
import 'package:prime_flutter/src/widgets/internal/focus_ring.dart';

Widget host(Widget child) {
  return PrimeApp(
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(alignment: Alignment.topLeft, child: child),
      ),
    ),
  );
}

/// Every semantics node the size of the whole test surface (800x600).
int fullScreenSemanticsNodes(WidgetTester tester) {
  final root = tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!;
  var count = 0;
  void visit(SemanticsNode node) {
    final empty = node.label.isEmpty && node.tooltip.isEmpty && node.childrenCount == 0;
    if (empty && node.rect.width >= 800 && node.rect.height >= 600) count++;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(root);
  return count;
}

/// The visible focus ring painted under [of].
Finder focusRing(Finder of) =>
    find.descendant(of: of, matching: find.byWidgetPredicate((w) => w is CustomPaint && w.foregroundPainter is FocusRingPainter));

/// The global rect of the ring's outer edge, from the single ring under [of].
Rect focusRingRect(WidgetTester tester, Finder of) {
  final finder = focusRing(of);
  final painter = tester.widget<CustomPaint>(finder).foregroundPainter! as FocusRingPainter;
  final box = tester.renderObject<RenderBox>(finder);
  return painter.ringRect(box.size).shift(box.localToGlobal(Offset.zero));
}

Future<void> pressKey(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

void main() {
  group('Floating', () {
    testWidgets('builds no overlay child while hidden', (tester) async {
      var builds = 0;
      Widget build(bool visible) => host(
        Floating(
          visible: visible,
          floatingBuilder: (context) {
            builds++;
            return const Text('popup');
          },
          child: const Text('anchor'),
        ),
      );

      await tester.pumpWidget(build(false));
      await tester.pump();
      expect(find.text('popup'), findsNothing);
      expect(find.byType(CompositedTransformFollower), findsNothing);
      expect(builds, 0);

      await tester.pumpWidget(build(true));
      expect(find.text('popup'), findsOneWidget);
      expect(builds, greaterThan(0));

      await tester.pumpWidget(build(false));
      expect(find.text('popup'), findsNothing);
      expect(find.byType(CompositedTransformFollower), findsNothing);
    });

    testWidgets('closed tooltips leave no full-screen semantics nodes', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pump();
      await tester.pumpWidget(
        host(
          Column(
            children: [
              for (var i = 0; i < 5; i++) Tooltip(message: 'Tip $i', child: Text('Target $i')),
              const IconButton(icon: Icon(PrimeIcons.plus), label: 'Add'),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(fullScreenSemanticsNodes(tester), 0);
      handle.dispose();
    });
  });

  group('Pressable', () {
    testWidgets('is exported, and with focusable takes focus and responds to Enter and Space', (tester) async {
      var taps = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        host(
          Pressable(
            focusable: true,
            focusNode: node,
            selected: true,
            onTap: () => taps++,
            builder: (context, hovered, pressed) => const SizedBox(width: 40, height: 40),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await pressKey(tester, LogicalKeyboardKey.enter);
      await pressKey(tester, LogicalKeyboardKey.space);
      expect(taps, 2);

      // A focus ring is painted once focus came from the keyboard.
      expect(focusRing(find.byType(Pressable)), findsOneWidget);

      final handle = tester.ensureSemantics();
      await tester.pump();
      expect(
        tester.getSemantics(find.byType(Pressable)),
        matchesSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isSelected: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasSelectedState: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('is not focusable unless asked', (tester) async {
      await tester.pumpWidget(host(Pressable(onTap: () {}, builder: (context, hovered, pressed) => const SizedBox(width: 40, height: 40))));
      expect(find.descendant(of: find.byType(Pressable), matching: find.byType(FocusableActionDetector)), findsNothing);
    });
  });

  group('Button', () {
    testWidgets('Enter and Space press a focused button, and not a disabled or loading one', (tester) async {
      var taps = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      Widget build({bool disabled = false, bool loading = false}) =>
          host(Button(label: const Text('Run'), focusNode: node, disabled: disabled, loading: loading, onPressed: () => taps++));

      await tester.pumpWidget(build());
      node.requestFocus();
      await tester.pump();
      await pressKey(tester, LogicalKeyboardKey.enter);
      await pressKey(tester, LogicalKeyboardKey.space);
      await tester.pump(const Duration(milliseconds: 100));
      expect(taps, 2);

      await tester.pumpWidget(build(loading: true));
      await tester.tap(find.byType(Button), warnIfMissed: false);
      await pressKey(tester, LogicalKeyboardKey.enter);
      expect(taps, 2);
      expect(find.byType(Progress), findsOneWidget);

      await tester.pumpWidget(build(disabled: true));
      await tester.tap(find.byType(Button), warnIfMissed: false);
      await pressKey(tester, LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 100));
      expect(taps, 2);
    });

    testWidgets('compact is 30px tall and medium 44px', (tester) async {
      await tester.pumpWidget(
        host(
          Column(
            children: [
              Button(label: const Text('Medium'), onPressed: () {}),
              Button(label: const Text('Compact'), size: ButtonSize.compact, onPressed: () {}),
            ],
          ),
        ),
      );
      expect(tester.getSize(find.byType(Button).first).height, 44);
      expect(tester.getSize(find.byType(Button).last).height, 30);
      final compactText = tester.widget<DefaultTextStyle>(
        find.ancestor(of: find.text('Compact'), matching: find.byType(DefaultTextStyle)).first,
      );
      expect(compactText.style.fontSize, 12);
    });

    testWidgets('a long label ellipsizes in a narrow box instead of overflowing', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 120,
            child: Button(icon: const Icon(PrimeIcons.plus), label: const Text('A label far too long for its box'), onPressed: () {}),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(Button)).width, lessThanOrEqualTo(120));
      final style = tester.widget<DefaultTextStyle>(
        find.ancestor(of: find.text('A label far too long for its box'), matching: find.byType(DefaultTextStyle)).first,
      );
      expect(style.overflow, TextOverflow.ellipsis);
      expect(style.maxLines, 1);
    });

    testWidgets('still sizes to its label inside a Row', (tester) async {
      await tester.pumpWidget(
        host(
          Row(
            children: [
              Button(label: const Text('One'), onPressed: () {}),
              Button(label: const Text('Two'), onPressed: () {}),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(Button).first).width, lessThan(200));
    });

    testWidgets('reports button, enabled and selected semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pump();
      await tester.pumpWidget(
        host(
          Column(
            children: [
              Button(label: const Text('On'), selected: true, onPressed: () {}),
              Button(label: const Text('Off'), disabled: true, onPressed: () {}),
            ],
          ),
        ),
      );
      final on = tester.getSemantics(find.byType(Button).first);
      expect(on.flagsCollection.isButton, isTrue);
      expect(on.flagsCollection.isSelected, Tristate.isTrue);
      expect(on.flagsCollection.isEnabled, Tristate.isTrue);
      final off = tester.getSemantics(find.byType(Button).last);
      expect(off.flagsCollection.isEnabled, Tristate.isFalse);
      handle.dispose();
    });

    testWidgets('selected tints the background and darkens the border', (tester) async {
      await tester.pumpWidget(
        host(
          Column(
            children: [
              Button(label: const Text('A'), onPressed: () {}),
              Button(label: const Text('B'), selected: true, onPressed: () {}),
            ],
          ),
        ),
      );
      BoxDecoration decorationOf(int i) =>
          tester
                  .widget<AnimatedContainer>(find.descendant(of: find.byType(Button).at(i), matching: find.byType(AnimatedContainer)))
                  .decoration!
              as BoxDecoration;
      final colors = PrimeColorScheme.light();
      expect(decorationOf(0).color, colors.actionNeutralBg);
      expect(decorationOf(1).color, Color.alphaBlend(colors.textPrimary.withValues(alpha: 0.1), colors.actionNeutralBg));
      expect((decorationOf(1).border! as Border).top.color, colors.textTertiary);
    });
  });

  group('IconButton', () {
    testWidgets('keeps its tooltip while disabled', (tester) async {
      await tester.pumpWidget(host(const IconButton(icon: Icon(PrimeIcons.plus), label: 'Add step', disabled: true)));
      expect(find.byWidgetPredicate((w) => w is Tooltip && w.message == 'Add step'), findsOneWidget);
      final handle = tester.ensureSemantics();
      await tester.pump();
      expect(tester.getSemantics(find.bySemanticsLabel('Add step')).tooltip, 'Add step');
      handle.dispose();
    });

    testWidgets('is pressed with Enter when focused', (tester) async {
      var taps = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(host(IconButton(icon: const Icon(PrimeIcons.plus), label: 'Add', focusNode: node, onPressed: () => taps++)));
      node.requestFocus();
      await tester.pump();
      await pressKey(tester, LogicalKeyboardKey.enter);
      expect(taps, 1);
    });
  });

  group('Switch', () {
    testWidgets('toggles with Space and Enter, and reports its toggled state', (tester) async {
      var value = false;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) =>
                Switch(value: value, focusNode: node, semanticLabel: 'Collisions', onChanged: (v) => setState(() => value = v)),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await pressKey(tester, LogicalKeyboardKey.space);
      expect(value, isTrue);
      await pressKey(tester, LogicalKeyboardKey.enter);
      expect(value, isFalse);

      final handle = tester.ensureSemantics();
      await tester.pump();
      final data = tester.getSemantics(find.byType(Switch));
      expect(data.label, 'Collisions');
      expect(data.flagsCollection.isToggled, Tristate.isFalse);
      expect(data.flagsCollection.isFocused, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('a disabled switch ignores the keyboard', (tester) async {
      var changes = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(host(Switch(value: false, disabled: true, focusNode: node, onChanged: (_) => changes++)));
      node.requestFocus();
      await tester.pump();
      await pressKey(tester, LogicalKeyboardKey.space);
      expect(changes, 0);
    });
  });

  group('SegmentedButton', () {
    testWidgets('a disabled segment ignores taps while the others work', (tester) async {
      var selected = {'a'};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => SegmentedButton<String>(
              segments: const {'a': Text('Alpha'), 'b': Text('Beta'), 'c': Text('Gamma')},
              selected: selected,
              disabledSegments: const {'b'},
              onSelectionChanged: (v) => setState(() => selected = v),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Beta'));
      await tester.pump();
      expect(selected, {'a'});
      await tester.tap(find.text('Gamma'));
      await tester.pump();
      expect(selected, {'c'});
    });

    testWidgets('segments are focusable, chosen with Enter, and report selection', (tester) async {
      var selected = {'a'};
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => SegmentedButton<String>(
              segments: const {'a': Text('Alpha'), 'b': Text('Beta')},
              selected: selected,
              onSelectionChanged: (v) => setState(() => selected = v),
            ),
          ),
        ),
      );
      await pressKey(tester, LogicalKeyboardKey.tab);
      await pressKey(tester, LogicalKeyboardKey.tab);
      await pressKey(tester, LogicalKeyboardKey.enter);
      expect(selected, {'b'});

      final handle = tester.ensureSemantics();
      await tester.pump();
      expect(tester.getSemantics(find.text('Beta')).flagsCollection.isSelected, Tristate.isTrue);
      expect(tester.getSemantics(find.text('Alpha')).flagsCollection.isSelected, Tristate.isFalse);
      handle.dispose();
    });

    testWidgets('long labels ellipsize in a narrow row', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 160,
            child: SegmentedButton<int>(
              segments: const {1: Text('Joint positions'), 2: Text('End effector pose')},
              selected: const {1},
              onSelectionChanged: (_) {},
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('TabBar', () {
    testWidgets('arrow keys select the neighbouring tab and tabs report selection', (tester) async {
      var index = 0;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 600,
            child: StatefulBuilder(
              builder: (context, setState) => TabBar(
                items: const [
                  Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.plus), Text('Teach')]),
                  Text('Run'),
                  Text('Logs'),
                ],
                selectedIndex: index,
                onDestinationSelected: (i) => setState(() => index = i),
              ),
            ),
          ),
        ),
      );
      await pressKey(tester, LogicalKeyboardKey.tab);
      await pressKey(tester, LogicalKeyboardKey.arrowRight);
      expect(index, 1);
      await pressKey(tester, LogicalKeyboardKey.arrowRight);
      expect(index, 2);
      await pressKey(tester, LogicalKeyboardKey.arrowRight);
      expect(index, 2);
      await pressKey(tester, LogicalKeyboardKey.arrowLeft);
      expect(index, 1);

      final handle = tester.ensureSemantics();
      await tester.pump();
      // The label is a node of its own inside the tab node.
      expect(tester.getSemantics(find.text('Run')).parent!.flagsCollection.isSelected, Tristate.isTrue);
      expect(tester.getSemantics(find.text('Logs')).parent!.flagsCollection.isSelected, Tristate.isFalse);
      handle.dispose();
    });

    testWidgets('icons follow the tab color, and center alignment centers the tabs', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 600,
            child: TabBar(
              items: const [Icon(PrimeIcons.plus), Text('Run')],
              selectedIndex: 1,
              alignment: TabBarAlignment.center,
              labelStyle: const TextStyle(fontSize: 14),
              onDestinationSelected: (_) {},
            ),
          ),
        ),
      );
      final colors = PrimeColorScheme.light();
      final iconTheme = IconTheme.of(tester.element(find.byType(Icon)));
      expect(iconTheme.color, colors.textTertiary);
      expect(iconTheme.size, 16);
      expect(tester.widget<RichText>(find.descendant(of: find.text('Run'), matching: find.byType(RichText))).text.style!.fontSize, 14);
      final left = tester.getTopLeft(find.byType(Icon)).dx;
      final right = tester.getTopRight(find.text('Run')).dx;
      expect((left + right) / 2, closeTo(16 + 300, 2));
    });
  });

  group('Dropdown', () {
    testWidgets('opens and picks with the keyboard, skipping disabled items', (tester) async {
      String? value;
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 200,
            child: StatefulBuilder(
              builder: (context, setState) => Dropdown<String>(
                value: value,
                items: const ['Joint', 'Linear', 'Arc'],
                disabledItems: const {'Linear'},
                focusNode: node,
                onChanged: (v) => setState(() => value = v),
              ),
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await pressKey(tester, LogicalKeyboardKey.arrowDown);
      expect(find.text('Arc'), findsOneWidget);
      await pressKey(tester, LogicalKeyboardKey.arrowDown);
      await pressKey(tester, LogicalKeyboardKey.enter);
      expect(value, 'Arc');
      expect(find.text('Linear'), findsNothing);
      expect(node.hasFocus, isTrue);

      await pressKey(tester, LogicalKeyboardKey.space);
      expect(find.text('Linear'), findsOneWidget);
      await pressKey(tester, LogicalKeyboardKey.escape);
      expect(find.text('Linear'), findsNothing);
      expect(value, 'Arc');
    });

    testWidgets('a disabled item ignores taps', (tester) async {
      String? value;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 200,
            child: Dropdown<String>(
              placeholder: 'Pick',
              items: const ['Joint', 'Linear'],
              disabledItems: const {'Linear'},
              onChanged: (v) => value = v,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Pick'));
      await tester.pump();
      await tester.tap(find.text('Linear'));
      await tester.pump();
      expect(value, isNull);
      expect(find.text('Linear'), findsOneWidget);
    });

    testWidgets('follows an enclosing Field state and is 28px tall when dense', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 200,
            child: Field(
              state: InputState.error,
              child: Dropdown<String>(items: ['a'], dense: true, placeholder: 'Pick'),
            ),
          ),
        ),
      );
      final box = tester.widget<Container>(
        find
            .descendant(of: find.byType(Dropdown<String>), matching: find.byWidgetPredicate((w) => w is Container && w.decoration != null))
            .first,
      );
      final border = (box.decoration! as BoxDecoration).border! as Border;
      expect(border.top.color, PrimeColorScheme.light().statusDangerDark);
      expect(tester.getSize(find.byType(Dropdown<String>)).height, 28);
    });
  });

  group('Dialog', () {
    Future<Future<String?>> open(
      WidgetTester tester, {
      List<DialogAction<String>>? actions,
      double width = 400,
      bool barrierDismissible = true,
    }) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
        ),
      );
      final result = Dialog.show<String>(
        context: ctx,
        title: const Text('Delete program'),
        semanticLabel: 'Delete program',
        width: width,
        barrierDismissible: barrierDismissible,
        actions: actions,
        child: const Text('This cannot be undone.'),
      );
      await tester.pump();
      return result;
    }

    testWidgets('Escape closes it with null', (tester) async {
      final result = await open(
        tester,
        actions: const [DialogAction(label: Text('Cancel'), value: 'cancel')],
      );
      await pressKey(tester, LogicalKeyboardKey.escape);
      expect(find.text('Delete program'), findsNothing);
      expect(await result, isNull);
    });

    testWidgets('Escape does nothing when neither the barrier nor a close button could close it', (tester) async {
      await open(
        tester,
        barrierDismissible: false,
        actions: const [DialogAction(label: Text('OK'), value: 'ok')],
      );
      await pressKey(tester, LogicalKeyboardKey.escape);
      expect(find.text('Delete program'), findsOneWidget);
    });

    testWidgets('Enter presses the primary action', (tester) async {
      final result = await open(
        tester,
        actions: const [
          DialogAction(label: Text('Cancel'), value: 'cancel'),
          DialogAction(label: Text('Delete'), value: 'delete', variant: ButtonVariant.danger),
        ],
      );
      await pressKey(tester, LogicalKeyboardKey.enter);
      expect(await result, 'delete');
    });

    testWidgets('a disabled action ignores taps and Enter', (tester) async {
      await open(
        tester,
        actions: const [
          DialogAction(label: Text('Cancel'), value: 'cancel'),
          DialogAction(label: Text('Delete'), value: 'delete', variant: ButtonVariant.primary, disabled: true),
        ],
      );
      await tester.tap(find.text('Delete'), warnIfMissed: false);
      await pressKey(tester, LogicalKeyboardKey.enter);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Delete program'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Delete program'), findsNothing);
    });

    testWidgets('takes a width, keeps Tab inside, and is announced as a dialog', (tester) async {
      await open(
        tester,
        width: 600,
        actions: const [
          DialogAction(label: Text('Cancel'), value: 'cancel'),
          DialogAction(label: Text('Delete'), value: 'delete', variant: ButtonVariant.primary),
        ],
      );
      final card = find.ancestor(of: find.text('This cannot be undone.'), matching: find.byType(Container)).last;
      // 600 plus the 24px margin on each side.
      expect(tester.getSize(card).width, 648);

      final inDialog = find.ancestor(of: find.text('Delete program'), matching: find.byType(FocusScope));
      for (var i = 0; i < 5; i++) {
        await pressKey(tester, LogicalKeyboardKey.tab);
        final focused = FocusManager.instance.primaryFocus!.context!;
        expect(find.descendant(of: inDialog.first, matching: find.byElementPredicate((e) => e == focused)), findsOneWidget);
      }

      final handle = tester.ensureSemantics();
      await tester.pump();
      final dialog = tester.getSemantics(find.byWidgetPredicate((w) => w is Semantics && w.properties.role == SemanticsRole.dialog));
      expect(dialog.flagsCollection.scopesRoute, isTrue);
      expect(dialog.role, SemanticsRole.dialog);
      expect(dialog.label, 'Delete program');
      handle.dispose();
    });

    testWidgets('content closes it with a value through Dialog.close', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(Dialog.close(ctx, 'outside'), isFalse);
      final result = Dialog.show<String>(
        context: ctx,
        child: Builder(builder: (content) => Input(onSubmit: (name) => name.isEmpty ? null : Dialog.close(content, name))),
      );
      await tester.pump();
      await tester.enterText(find.byType(EditableText), '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.byType(Input), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'pick and place');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.byType(Input), findsNothing);
      expect(await result, 'pick and place');
    });

    testWidgets('gives focus back when it closes', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      late BuildContext ctx;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              ctx = context;
              return Button(label: const Text('Open'), focusNode: node, onPressed: () {});
            },
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      Dialog.show<void>(context: ctx, child: const Text('Body'));
      await tester.pump();
      expect(node.hasFocus, isFalse);
      await pressKey(tester, LogicalKeyboardKey.escape);
      expect(node.hasFocus, isTrue);
    });
  });

  group('Toast', () {
    testWidgets('returns a handle, and a new toast replaces the one on screen', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
        ),
      );
      final first = Toast.show(ctx, message: 'Saved');
      await tester.pump();
      expect(first.isActive, isTrue);
      final second = Toast.show(ctx, message: 'Saved again', icon: PrimeIcons.information);
      await tester.pump();
      expect(first.isActive, isFalse);
      expect(find.text('Saved'), findsNothing);
      expect(find.text('Saved again'), findsOneWidget);
      expect(find.byIcon(PrimeIcons.information), findsOneWidget);

      second.dismiss();
      await tester.pumpAndSettle();
      expect(second.isActive, isFalse);
      expect(find.text('Saved again'), findsNothing);
    });

    testWidgets('replace: false keeps the earlier toast', (tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
        ),
      );
      Toast.show(ctx, message: 'One');
      Toast.show(ctx, message: 'Two', replace: false);
      await tester.pump();
      expect(find.text('One'), findsOneWidget);
      expect(find.text('Two'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(find.text('One'), findsNothing);
    });
  });

  group('Input', () {
    testWidgets('onSubmit receives the text, and style is merged over the default', (tester) async {
      String? submitted;
      var plain = 0;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: Input(style: PrimeTypography.mono, onSubmit: (v) => submitted = v, onSubmitted: () => plain++),
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), '{"speed": 50}');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(submitted, '{"speed": 50}');
      expect(plain, 1);
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.style.fontFamily, contains('RobotoMono'));
      expect(editable.style.fontSize, 13);
      expect(editable.style.color, PrimeColorScheme.light().inputText);
    });
  });

  group('small additions', () {
    testWidgets('Label trailing sits at the far end', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 300,
            child: Label(label: Text('Speed'), trailing: Text('50%'), child: Input()),
          ),
        ),
      );
      expect(tester.getTopRight(find.text('50%')).dx, closeTo(16 + 300, 0.5));
    });

    testWidgets('Divider spacing pads above and below', (tester) async {
      await tester.pumpWidget(host(const Column(children: [SizedBox(width: 100, child: Divider(spacing: 8))])));
      expect(tester.getSize(find.byType(Divider)).height, 17);
    });

    testWidgets('StatusPill has an info variant and can keep case', (tester) async {
      await tester.pumpWidget(host(const StatusPill(label: 'Running step 2', variant: StatusPillVariant.info, uppercase: false)));
      expect(find.text('Running step 2'), findsOneWidget);
      final text = tester.widget<Text>(find.text('Running step 2'));
      expect(text.style!.color, PrimeColorScheme.light().statusInfoDark);
    });

    testWidgets('Badge takes an icon size', (tester) async {
      await tester.pumpWidget(host(const Badge(icon: Icon(PrimeIcons.plus), iconSize: 14, child: Text('New'))));
      expect(IconTheme.of(tester.element(find.byType(Icon))).size, 14);
    });

    testWidgets('ListItem selected, accent and dense', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pump();
      await tester.pumpWidget(
        host(
          Column(
            children: [
              SizedBox(
                width: 300,
                child: ListItem(
                  title: const Text('Step 1'),
                  selected: true,
                  dense: true,
                  accentColor: const Color(0xFF2E67D3),
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ),
      );
      expect(tester.getSize(find.byType(ListItem)).height, 36);
      expect(tester.getSemantics(find.text('Step 1')).flagsCollection.isSelected, Tristate.isTrue);
      final accent = find.descendant(
        of: find.byType(ListItem),
        matching: find.byWidgetPredicate(
          (w) => w is DecoratedBox && w.decoration is BoxDecoration && ((w.decoration as BoxDecoration).border as Border?)?.left.width == 3,
        ),
      );
      expect(accent, findsOneWidget);
      handle.dispose();
    });

    testWidgets('ProgressBar fills its fraction and reports a percentage', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pump();
      await tester.pumpWidget(host(const SizedBox(width: 200, child: ProgressBar(value: 0.25, semanticLabel: 'Upload'))));
      final fill = find.descendant(of: find.byType(ProgressBar), matching: find.byType(FractionallySizedBox));
      expect(tester.getSize(fill).width, 50);
      final data = tester.getSemantics(find.byType(ProgressBar));
      expect(data.label, 'Upload');
      expect(data.value, '25%');
      handle.dispose();
    });

    testWidgets('ProgressBar without a value sweeps', (tester) async {
      await tester.pumpWidget(host(const SizedBox(width: 200, child: ProgressBar())));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.descendant(of: find.byType(ProgressBar), matching: find.byType(CustomPaint)), findsWidgets);
      await tester.pumpWidget(host(const SizedBox(width: 200, child: ProgressBar(value: 1))));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('Card shows a title row and can be tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: Card(title: const Text('Joints'), trailing: const Text('6'), onTap: () => taps++, child: const Text('Body')),
          ),
        ),
      );
      await tester.tap(find.text('Body'));
      expect(taps, 1);
      expect(tester.getTopLeft(find.text('Joints')).dy, lessThan(tester.getTopLeft(find.text('Body')).dy));
    });

    testWidgets('DragHandle reorders a ReorderableList', (tester) async {
      final items = ['a', 'b', 'c'];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            height: 300,
            child: StatefulBuilder(
              builder: (context, setState) => ReorderableList(
                itemCount: items.length,
                proxyDecorator: DragHandle.proxyDecorator,
                onReorderItem: (from, to) => setState(() => items.insert(to, items.removeAt(from))),
                itemBuilder: (context, i) => SizedBox(
                  key: ValueKey(items[i]),
                  height: 40,
                  child: Row(
                    children: [
                      DragHandle(index: i),
                      Text(items[i]),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(tester.getCenter(find.byType(DragHandle).first));
      for (var i = 0; i < 10; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(items.first, isNot('a'));
    });

    test('text theme and scheme have the web sizes and colors', () {
      final text = PrimeTextTheme.withColorScheme(PrimeColorScheme.light());
      expect(text.bodyCompact.fontSize, 13);
      expect(text.bodyXSmall.fontSize, 12);
      expect(text.mono.fontFamily, contains('RobotoMono'));
      expect(text.mono.fontWeight, FontWeight.w400);
      final scheme = PrimeColorScheme.light();
      expect(scheme.borderMedium, PrimeColors.gray4);
      expect(scheme.statusWarningText, PrimeColors.warningText);
      expect(scheme.statusSuccessBright, PrimeColors.successBright);
      expect(scheme.copyWith(borderMedium: const Color(0xFF123456)).borderMedium, const Color(0xFF123456));
    });
  });

  group('press and hold', () {
    Widget holdable({required List<String> log, bool disabled = false, bool withTap = true, FocusNode? focusNode}) {
      return Pressable(
        focusable: true,
        focusNode: focusNode,
        disabled: disabled,
        semanticLabel: 'Jog',
        onTap: withTap ? () => log.add('tap') : null,
        onPressStart: () => log.add('start'),
        onPressEnd: () => log.add('end'),
        builder: (context, hovered, pressed) => SizedBox(width: 60, height: 30, child: Text(pressed ? 'held' : 'idle')),
      );
    }

    testWidgets('Pressable reports a pointer hold from down to up, then the tap', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(host(holdable(log: log)));
      final gesture = await tester.startGesture(tester.getCenter(find.byType(Pressable)));
      await tester.pump(const Duration(seconds: 2));
      expect(log, ['start']);
      expect(find.text('held'), findsOneWidget);
      await gesture.up();
      await tester.pump();
      expect(log, ['start', 'end', 'tap']);
      expect(find.text('idle'), findsOneWidget);
    });

    testWidgets('a cancelled pointer ends the hold, without a tap', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(host(holdable(log: log)));
      final gesture = await tester.startGesture(tester.getCenter(find.byType(Pressable)));
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.cancel();
      await tester.pump();
      expect(log, ['start', 'end']);
    });

    testWidgets('a secondary mouse button does not start a hold', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(host(holdable(log: log)));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(Pressable)),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await gesture.up();
      await tester.pump();
      expect(log, isEmpty);
    });

    testWidgets('Space and Enter hold from key down to key up, ignoring repeats, then tap', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(host(holdable(log: log)));
      await pressKey(tester, LogicalKeyboardKey.tab);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(log, ['start']);
      expect(find.text('held'), findsOneWidget);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(log, ['start', 'end', 'tap']);

      log.clear();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(log, ['start', 'end', 'tap']);
    });

    testWidgets('losing focus ends a keyboard hold', (tester) async {
      final log = <String>[];
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              holdable(log: log),
              Focus(focusNode: other, child: const Text('other')),
            ],
          ),
        ),
      );
      await pressKey(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.pump();
      other.requestFocus();
      await tester.pump();
      expect(log, ['start', 'end']);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(log, ['start', 'end']);
    });

    testWidgets('disabling or removing the control mid-hold ends the hold once', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(host(holdable(log: log)));
      final gesture = await tester.startGesture(tester.getCenter(find.byType(Pressable)));
      await tester.pump();
      await tester.pumpWidget(host(holdable(log: log, disabled: true)));
      await tester.pump();
      expect(log, ['start', 'end']);
      await gesture.up();
      await tester.pump();
      expect(log, ['start', 'end']);

      log.clear();
      await tester.pumpWidget(host(holdable(log: log)));
      final second = await tester.startGesture(tester.getCenter(find.byType(Pressable)));
      await tester.pump();
      await tester.pumpWidget(host(const SizedBox()));
      await tester.pump();
      expect(log, ['start', 'end']);
      await second.up();
    });

    testWidgets('claims the tap from a tappable ancestor even without onTap', (tester) async {
      final log = <String>[];
      var rowTaps = 0;
      await tester.pumpWidget(
        host(
          GestureDetector(
            onTap: () => rowTaps++,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: holdable(log: log, withTap: false),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(Pressable));
      await tester.pump();
      expect(log, ['start', 'end']);
      expect(rowTaps, 0);
    });

    testWidgets('a screen reader activation starts, ends and taps', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await tester.pumpWidget(host(holdable(log: log)));
      final node = tester.getSemantics(find.byType(Pressable));
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.label, startsWith('Jog'));
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      node.owner!.performAction(node.id, SemanticsAction.tap);
      await tester.pump();
      expect(log, ['start', 'end', 'tap']);
      handle.dispose();
    });

    testWidgets('Button holds with the pointer and the keyboard and stays pressed while held', (tester) async {
      final log = <String>[];
      Widget build({bool loading = false}) => host(
        Button(
          label: const Text('Jog'),
          loading: loading,
          onPressStart: () => log.add('start'),
          onPressEnd: () => log.add('end'),
          onPressed: () => log.add('pressed'),
        ),
      );
      Color fill() {
        final container = tester.widget<AnimatedContainer>(
          find.descendant(of: find.byType(Button), matching: find.byType(AnimatedContainer)),
        );
        return (container.decoration! as BoxDecoration).color!;
      }

      await tester.pumpWidget(build());
      final idle = fill();
      final gesture = await tester.startGesture(tester.getCenter(find.byType(Button)));
      await tester.pump(const Duration(seconds: 1));
      expect(log, ['start']);
      expect(fill(), isNot(idle));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 200));
      expect(log, ['start', 'end', 'pressed']);
      expect(fill(), idle);

      log.clear();
      await pressKey(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.pump(const Duration(milliseconds: 500));
      expect(log, ['start']);
      expect(fill(), isNot(idle));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pump(const Duration(milliseconds: 200));
      expect(log, ['start', 'end', 'pressed']);

      log.clear();
      final again = await tester.startGesture(tester.getCenter(find.byType(Button)));
      await tester.pump();
      await tester.pumpWidget(build(loading: true));
      await tester.pump();
      expect(log, ['start', 'end']);
      await again.up();
      await tester.pump(const Duration(milliseconds: 200));
      expect(log, ['start', 'end']);
    });

    testWidgets('Button without hold callbacks still presses on key down', (tester) async {
      var presses = 0;
      await tester.pumpWidget(host(Button(label: const Text('Go'), onPressed: () => presses++)));
      await pressKey(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(presses, 1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('a hold Button with no onPressed is a button with a tap action for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await tester.pumpWidget(
        host(Button(label: const Text('Jog'), onPressStart: () => log.add('start'), onPressEnd: () => log.add('end'))),
      );
      final node = tester.getSemantics(find.byType(Button));
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.flagsCollection.isEnabled, Tristate.isTrue);
      node.owner!.performAction(node.id, SemanticsAction.tap);
      await tester.pump();
      expect(log, ['start', 'end']);
      handle.dispose();
    });
  });

  group('Card clipping and compact title', () {
    testWidgets('clipBehavior clips inside the border; the default does not clip', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 200,
            child: Card(padding: EdgeInsets.zero, child: Text('rows')),
          ),
        ),
      );
      expect(find.descendant(of: find.byType(Card), matching: find.byType(ClipRRect)), findsNothing);

      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 200,
            child: Card(padding: EdgeInsets.zero, clipBehavior: Clip.antiAlias, child: Text('rows')),
          ),
        ),
      );
      final clip = tester.widget<ClipRRect>(find.descendant(of: find.byType(Card), matching: find.byType(ClipRRect)));
      final radius = PrimeTheme.of(tester.element(find.text('rows'))).cornerRadius;
      expect(clip.clipBehavior, Clip.antiAlias);
      expect(clip.borderRadius, BorderRadius.circular(radius - 1));
      // Inset by the 1px border.
      expect(tester.getTopLeft(find.byType(ClipRRect)) - tester.getTopLeft(find.byType(Card)), const Offset(1, 1));
    });

    testWidgets('compact uses a 13px title', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 200,
            child: Card(title: Text('Joints'), compact: true, child: Text('Body')),
          ),
        ),
      );
      expect(DefaultTextStyle.of(tester.element(find.text('Joints'))).style.fontSize, 13);
    });
  });

  group('Dialog actions that follow the content', () {
    Future<BuildContext> pumpHost(WidgetTester tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
        ),
      );
      return ctx;
    }

    Button buttonFor(WidgetTester tester, String label) =>
        tester.widget<Button>(find.ancestor(of: find.text(label), matching: find.byType(Button)));

    testWidgets('DialogActions in the content enable, load and close as the form changes', (tester) async {
      final ctx = await pumpHost(tester);
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      var saving = false;
      final result = Dialog.show<String>(
        context: ctx,
        title: const Text('Rename'),
        compact: true,
        child: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Input(controller: controller, onChanged: (_) => setState(() {})),
              DialogActions<String>(
                actions: [
                  const DialogAction(label: Text('Cancel')),
                  DialogAction(
                    label: const Text('Save'),
                    variant: ButtonVariant.primary,
                    disabled: controller.text.trim().isEmpty,
                    loading: saving,
                    onPressed: () async {
                      setState(() => saving = true);
                      await Future<void>.delayed(const Duration(milliseconds: 100));
                      if (context.mounted) Dialog.close(context, controller.text);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      expect(buttonFor(tester, 'Save').disabled, isTrue);
      expect(buttonFor(tester, 'Save').size, ButtonSize.compact);
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Save'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'Pick');
      await tester.pump();
      expect(buttonFor(tester, 'Save').disabled, isFalse);

      // Enter outside the text field presses the content's default action.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(buttonFor(tester, 'Save').loading, isTrue);
      expect(find.text('Save'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump();
      expect(await result, 'Pick');
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('a content action without onPressed closes with its value', (tester) async {
      final ctx = await pumpHost(tester);
      final result = Dialog.show<String>(
        context: ctx,
        child: const DialogActions<String>(
          actions: [DialogAction(label: Text('Keep'), value: 'keep')],
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Keep'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(await result, 'keep');
    });

    testWidgets('an action with onPressed keeps the dialog open', (tester) async {
      final ctx = await pumpHost(tester);
      var presses = 0;
      Dialog.show<String>(
        context: ctx,
        actions: [DialogAction(label: const Text('Apply'), variant: ButtonVariant.primary, onPressed: () => presses++)],
        child: const Text('Body'),
      );
      await tester.pump();
      await tester.tap(find.text('Apply'));
      await tester.pump();
      expect(presses, 1);
      expect(find.text('Body'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 2);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump(const Duration(milliseconds: 100));
    });

    testWidgets('compact uses a 14px title, 13px content and 30px buttons', (tester) async {
      final ctx = await pumpHost(tester);
      Dialog.show<bool>(
        context: ctx,
        title: const Text('Delete step'),
        compact: true,
        actions: const [DialogAction(label: Text('Cancel'), value: false)],
        child: const Text('Body'),
      );
      await tester.pump();
      expect(DefaultTextStyle.of(tester.element(find.text('Delete step'))).style.fontSize, 14);
      expect(DefaultTextStyle.of(tester.element(find.text('Body'))).style.fontSize, 13);
      expect(tester.getSize(find.byType(Button)).height, 30);
    });
  });

  group('Toast keyboard, semantics, compact and views', () {
    Future<BuildContext> pumpHost(WidgetTester tester) async {
      late BuildContext ctx;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              ctx = context;
              return const SizedBox();
            },
          ),
        ),
      );
      return ctx;
    }

    testWidgets('the close button takes focus, closes with Enter and holds the toast up while focused', (tester) async {
      final handle = tester.ensureSemantics();
      final ctx = await pumpHost(tester);
      final toast = Toast.show(ctx, message: 'Saved', duration: const Duration(seconds: 2));
      // The first frame starts the fade-in; the toast joins the semantics tree once it is visible.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final close = find.bySemanticsLabel('Dismiss notification');
      expect(close, findsOneWidget);
      final closeNode = tester.getSemantics(close);
      expect(closeNode.flagsCollection.isButton, isTrue);
      expect(closeNode.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

      await pressKey(tester, LogicalKeyboardKey.tab);
      expect(tester.getSemantics(close).flagsCollection.isFocused, Tristate.isTrue);
      await tester.pump(const Duration(seconds: 5));
      expect(toast.isActive, isTrue);

      await pressKey(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(toast.isActive, isFalse);
      handle.dispose();
    });

    testWidgets('is a live region, so screen readers announce it', (tester) async {
      final handle = tester.ensureSemantics();
      final ctx = await pumpHost(tester);
      Toast.show(ctx, message: 'Saved');
      // The first frame starts the fade-in; the toast joins the semantics tree once it is visible.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final node = tester.getSemantics(find.text('Saved'));
      SemanticsNode? live = node;
      while (live != null && !live.flagsCollection.isLiveRegion) {
        live = live.parent;
      }
      expect(live, isNotNull);
      handle.dispose();
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('compact uses 13px text, a 16px icon and a 36px minimum height', (tester) async {
      await tester.pumpWidget(host(const Toast(message: 'Saved', compact: true)));
      expect(DefaultTextStyle.of(tester.element(find.text('Saved'))).style.fontSize, 13);
      expect(tester.getSize(find.byIcon(PrimeIcons.domain)).height, 16);
      expect(tester.getSize(find.byType(Toast)).height, 36);

      await tester.pumpWidget(host(const Toast(message: 'Saved')));
      expect(tester.getSize(find.byType(Toast)).height, 48);
    });

    testWidgets('replaces only the toast in its own view', (tester) async {
      late BuildContext left;
      late BuildContext right;
      Widget app(void Function(BuildContext) capture) => PrimeApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              capture(context);
              return const SizedBox();
            },
          ),
        ),
      );
      // Two apps side by side stand in for two Flutter views on one web page: each has its own Overlay.
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: [
              Expanded(child: app((c) => left = c)),
              Expanded(child: app((c) => right = c)),
            ],
          ),
        ),
      );
      final a = Toast.show(left, message: 'Left one');
      final b = Toast.show(right, message: 'Right one');
      await tester.pump();
      expect(a.isActive, isTrue);
      expect(b.isActive, isTrue);

      final a2 = Toast.show(left, message: 'Left two');
      await tester.pump();
      expect(a.isActive, isFalse);
      expect(a2.isActive, isTrue);
      expect(b.isActive, isTrue);
      expect(find.text('Right one'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });

  group('Notify keyboard and semantics', () {
    testWidgets('notifications are live regions, and focusing dismiss pauses the countdown', (tester) async {
      final handle = tester.ensureSemantics();
      late BuildContext ctx;
      await tester.pumpWidget(
        PrimeApp(
          builder: (context, child) => NotificationContainer(duration: const Duration(seconds: 2), child: child!),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                ctx = context;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      Notify.of(ctx).info('Renamed');
      // The first frame starts the fade-in; the toast joins the semantics tree once it is visible.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      SemanticsNode? live = tester.getSemantics(find.text('Renamed'));
      while (live != null && !live.flagsCollection.isLiveRegion) {
        live = live.parent;
      }
      expect(live, isNotNull);

      await pressKey(tester, LogicalKeyboardKey.tab);
      expect(tester.getSemantics(find.bySemanticsLabel('Dismiss notification')).flagsCollection.isFocused, Tristate.isTrue);
      await tester.pump(const Duration(seconds: 5));
      expect(find.text('Renamed'), findsOneWidget);

      await pressKey(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Renamed'), findsNothing);
      handle.dispose();
    });
  });

  group('ListItem focus and isolated trailing', () {
    testWidgets('a tappable item takes focus, presses with Enter and Space, and is a button', (tester) async {
      final handle = tester.ensureSemantics();
      var presses = 0;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: ListItem(title: const Text('Step 1'), onPressed: () => presses++),
          ),
        ),
      );
      final node = tester.getSemantics(find.text('Step 1'));
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      await pressKey(tester, LogicalKeyboardKey.tab);
      await pressKey(tester, LogicalKeyboardKey.enter);
      await pressKey(tester, LogicalKeyboardKey.space);
      expect(presses, 2);
      handle.dispose();
    });

    testWidgets('without isolateTrailing, the trailing area is part of the item', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: ListItem(title: const Text('Step 1'), trailing: const Text('arm'), onPressed: () => presses++),
          ),
        ),
      );
      await tester.tap(find.text('arm'));
      expect(presses, 1);
    });

    testWidgets('isolateTrailing keeps taps, holds, hover and semantics of the trailing out of the item', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 360,
            child: ListItem(
              title: const Text('Step 1'),
              onPressed: () => log.add('item'),
              isolateTrailing: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('arm'),
                  Button(
                    label: const Text('Hold'),
                    size: ButtonSize.compact,
                    onPressStart: () => log.add('start'),
                    onPressEnd: () => log.add('end'),
                  ),
                  IconButton(icon: const Icon(PrimeIcons.trashCanOutline), label: 'Delete', onPressed: () => log.add('delete')),
                ],
              ),
            ),
          ),
        ),
      );
      Color? fill() {
        final container = tester.widget<AnimatedContainer>(
          find.ancestor(of: find.text('Step 1'), matching: find.byType(AnimatedContainer)).last,
        );
        return (container.decoration! as BoxDecoration).color;
      }

      final idle = fill();

      await tester.tap(find.text('arm'));
      await tester.tap(find.byType(IconButton));
      final hold = await tester.startGesture(tester.getCenter(find.text('Hold')));
      await tester.pump(const Duration(milliseconds: 600));
      expect(fill(), idle);
      await hold.up();
      await tester.pump();
      expect(log, ['delete', 'start', 'end']);

      await tester.tap(find.text('Step 1'));
      expect(log.last, 'item');

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.text('arm')));
      await tester.pump();
      expect(fill(), idle);
      await mouse.moveTo(tester.getCenter(find.text('Step 1')));
      await tester.pump();
      expect(fill(), isNot(idle));
      await mouse.removePointer();

      final item = tester.getSemantics(find.text('Step 1'));
      expect(item.flagsCollection.isButton, isTrue);
      expect(item.label, isNot(contains('arm')));
      expect(item.label, isNot(contains('Delete')));
      final delete = tester.getSemantics(find.bySemanticsLabel('Delete'));
      expect(delete.flagsCollection.isButton, isTrue);
      expect(delete.parent, isNot(item));
      handle.dispose();
      await tester.pump(const Duration(milliseconds: 100));
    });
  });

  group('compact IconButton and SegmentedButton, TabBar options', () {
    testWidgets('IconButton compact is 30x30 with a 16px icon', (tester) async {
      await tester.pumpWidget(host(IconButton(icon: const Icon(PrimeIcons.plus), size: IconButtonSize.compact, onPressed: () {})));
      expect(tester.getSize(find.byType(IconButton)), const Size(30, 30));
      expect(tester.getSize(find.byIcon(PrimeIcons.plus)), const Size(16, 16));
    });

    testWidgets('SegmentedButton compact is 30px tall with 12px text', (tester) async {
      await tester.pumpWidget(
        host(
          SegmentedButton<int>(
            segments: const {0: Text('Joint'), 1: Text('Cartesian')},
            selected: const {0},
            compact: true,
            onSelectionChanged: (_) {},
          ),
        ),
      );
      expect(tester.getSize(find.byType(SegmentedButton<int>)).height, 30);
      expect(DefaultTextStyle.of(tester.element(find.text('Joint'))).style.fontSize, 12);
    });

    testWidgets('TabBar takes a height and a fade color', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 400,
            child: TabBar(
              items: const [Text('Teach'), Text('Run')],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              height: 36,
              fadeColor: const Color(0xFFFFFFFF),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(TabBar)).height, 36);
      expect(const TabBar(items: [], selectedIndex: 0, onDestinationSelected: print, height: 36).preferredSize.height, 36);
      final gradients = tester
          .widgetList<Container>(find.descendant(of: find.byType(TabBar), matching: find.byType(Container)))
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .map((d) => d.gradient)
          .whereType<LinearGradient>();
      expect(gradients, hasLength(2));
      for (final g in gradients) {
        expect(g.colors.first, const Color(0xFFFFFFFF));
      }
    });

    testWidgets('a tab label is a text node of its own inside the tab', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 400,
            child: TabBar(items: const [Text('Teach'), Text('Run')], selectedIndex: 0, onDestinationSelected: (_) {}),
          ),
        ),
      );
      final label = tester.getSemantics(find.text('Teach'));
      expect(label.label, 'Teach');
      final tab = label.parent!;
      expect(tab.role, SemanticsRole.tab);
      expect(tab.label, isEmpty);
      expect(tab.flagsCollection.isSelected, Tristate.isTrue);
      handle.dispose();
    });

    testWidgets('a disabled DragHandle keeps its tooltip', (tester) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            height: 100,
            child: ReorderableList(
              itemCount: 1,
              onReorderItem: (_, _) {},
              itemBuilder: (context, i) => Row(
                key: const ValueKey('a'),
                children: const [DragHandle(index: 0, enabled: false, tooltip: "Can't reorder while running")],
              ),
            ),
          ),
        ),
      );
      expect(find.byWidgetPredicate((w) => w is Tooltip && w.message == "Can't reorder while running"), findsOneWidget);
    });
  });

  group('controls under a SelectionArea', () {
    Widget selectable({bool disabled = false, ValueChanged<SelectedContent?>? onSelectionChanged}) {
      return PrimeApp(
        home: Scaffold(
          body: SelectionArea(
            onSelectionChanged: onSelectionChanged,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Before text'),
                  Button(label: const Text('Save'), disabled: disabled, onPressed: () {}),
                  SizedBox(
                    width: 500,
                    child: TabBar(items: const [Text('Program'), Text('Teach')], selectedIndex: 0, onDestinationSelected: (_) {}),
                  ),
                  SegmentedButton<String>(
                    segments: const {'a': Text('Alpha'), 'b': Text('Beta')},
                    selected: const {'a'},
                    disabledSegments: disabled ? const {'a', 'b'} : const {},
                    onSelectionChanged: (_) {},
                  ),
                  SizedBox(
                    width: 400,
                    child: ListItem(title: const Text('Tappable item'), onPressed: () {}),
                  ),
                  const SizedBox(width: 400, child: ListItem(title: Text('Static item'))),
                  Checkbox(checked: false, disabled: disabled, label: const Text('Check me'), onChanged: (_) {}),
                  SizedBox(
                    width: 300,
                    child: Dropdown<String>(value: 'Linear', items: const ['Linear', 'Arc'], disabled: disabled, onChanged: (_) {}),
                  ),
                  const Text('After text'),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Future<MouseCursor?> cursorOver(WidgetTester tester, Finder finder) async {
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse, pointer: 1);
      await gesture.addPointer(location: tester.getCenter(finder));
      await tester.pump();
      final cursor = RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
      await gesture.removePointer();
      await tester.pump();
      return cursor;
    }

    const controlLabels = ['Save', 'Program', 'Teach', 'Alpha', 'Beta', 'Tappable item', 'Check me', 'Linear'];

    setUp(() {
      final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.physicalSize = const Size(800, 1000);
      view.devicePixelRatio = 1;
    });

    tearDown(() {
      final view = TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });

    testWidgets('a drag across the controls selects only the plain text', (tester) async {
      SelectedContent? content;
      await tester.pumpWidget(selectable(onSelectionChanged: (value) => content = value));

      final gesture = await tester.startGesture(tester.getTopLeft(find.text('Before text')), kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await tester.pump();
      await gesture.moveTo(tester.getBottomRight(find.text('After text')));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      final text = content?.plainText ?? '';
      expect(text, contains('Before text'));
      expect(text, contains('Static item'));
      expect(text, contains('After text'));
      for (final label in controlLabels) {
        expect(text, isNot(contains(label)), reason: '"$label" is a control label');
      }
    });

    testWidgets('the pointer over a control label is the click cursor, and plain text keeps the text cursor', (tester) async {
      await tester.pumpWidget(selectable());
      for (final label in controlLabels) {
        expect(await cursorOver(tester, find.text(label)), SystemMouseCursors.click, reason: label);
      }
      expect(await cursorOver(tester, find.text('Before text')), SystemMouseCursors.text);
      expect(await cursorOver(tester, find.text('Static item')), SystemMouseCursors.text);
    });

    testWidgets('the pointer over a disabled control label is the forbidden cursor', (tester) async {
      await tester.pumpWidget(selectable(disabled: true));
      for (final label in ['Save', 'Alpha', 'Beta', 'Check me', 'Linear']) {
        expect(await cursorOver(tester, find.text(label)), SystemMouseCursors.forbidden, reason: label);
      }
    });
  });

  group('focus ring clears the content', () {
    /// Fails unless [content] lies inside the ring's inner edge with at least [margin] to spare on every side.
    void expectClear(Rect ring, Rect content, String reason, {double margin = 2}) {
      final inner = ring.deflate(FocusRing.width + margin);
      expect(
        inner.left <= content.left && inner.top <= content.top && inner.right >= content.right && inner.bottom >= content.bottom,
        isTrue,
        reason: '$reason: ring $ring, content $content',
      );
    }

    Future<void> focusFirst(WidgetTester tester) => pressKey(tester, LogicalKeyboardKey.tab);

    Widget tabs({double height = 44, TextStyle? labelStyle}) => SizedBox(
      width: 600,
      child: TabBar(
        height: height,
        labelStyle: labelStyle,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        items: const [
          Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.robotOutline), Text('Teach')]),
          Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.playCircleOutline), Text('Run')]),
        ],
      ),
    );

    for (final compact in [false, true]) {
      testWidgets('on a TabBar tab ${compact ? 'at height 36 with 13px labels' : 'at the default size'}', (tester) async {
        await tester.pumpWidget(
          host(
            Builder(
              builder: (context) => tabs(
                height: compact ? 36 : 44,
                labelStyle: compact ? PrimeTheme.of(context).textTheme.bodyCompact.copyWith(fontWeight: FontWeight.w500) : null,
              ),
            ),
          ),
        );
        final bar = tester.getRect(find.byType(TabBar));
        for (final (label, icon) in [('Teach', PrimeIcons.robotOutline), ('Run', PrimeIcons.playCircleOutline)]) {
          await pressKey(tester, LogicalKeyboardKey.tab);
          final tab = find.ancestor(of: find.text(label), matching: find.byType(Pressable));
          final ring = focusRingRect(tester, tab);
          expectClear(ring, tester.getRect(find.text(label)), label);
          expectClear(ring, tester.getRect(find.byIcon(icon)), '$label icon');
          // Inside the bar and its scroll view's clip, so no edge is cut off.
          expect(ring.top >= bar.top && ring.bottom <= bar.bottom && ring.left >= bar.left, isTrue, reason: '$label ring $ring in $bar');
          expect(focusRing(find.byType(TabBar)), findsOneWidget);
        }
      });
    }

    testWidgets('on Buttons at both sizes, and with no padding', (tester) async {
      for (final (size, padding) in [
        (ButtonSize.medium, null),
        (ButtonSize.compact, null),
        (ButtonSize.medium, EdgeInsets.zero),
        (ButtonSize.compact, const EdgeInsets.symmetric(horizontal: 1)),
      ]) {
        await tester.pumpWidget(
          host(
            Button(
              key: UniqueKey(),
              icon: const Icon(PrimeIcons.plus),
              label: const Text('Run'),
              size: size,
              padding: padding,
              onPressed: () {},
            ),
          ),
        );
        await focusFirst(tester);
        final ring = focusRingRect(tester, find.byType(Button));
        expectClear(ring, tester.getRect(find.text('Run')), '$size $padding label');
        expectClear(ring, tester.getRect(find.byIcon(PrimeIcons.plus)), '$size $padding icon');
      }
    });

    testWidgets('keeps the default Button ring on the button face', (tester) async {
      await tester.pumpWidget(host(Button(label: const Text('Run'), onPressed: () {})));
      await focusFirst(tester);
      expect(focusRingRect(tester, find.byType(Button)), tester.getRect(find.byType(Button)));
    });

    testWidgets('on IconButtons, segments, list items and a card', (tester) async {
      Future<void> check(Widget widget, Finder control, List<Finder> content) async {
        await tester.pumpWidget(host(KeyedSubtree(key: UniqueKey(), child: widget)));
        await focusFirst(tester);
        final ring = focusRingRect(tester, control);
        for (final item in content) {
          expectClear(ring, tester.getRect(item), item.describeMatch(Plurality.one));
        }
      }

      for (final size in IconButtonSize.values) {
        await check(
          IconButton(icon: const Icon(PrimeIcons.plus), size: size, onPressed: () {}),
          find.byType(IconButton),
          [find.byIcon(PrimeIcons.plus)],
        );
      }
      for (final compact in [false, true]) {
        await check(
          SegmentedButton<int>(segments: const {1: Text('Joint'), 2: Text('Tool')}, selected: const {1}, compact: compact, onSelectionChanged: (_) {}),
          find.ancestor(of: find.text('Joint'), matching: find.byType(Pressable)),
          [find.text('Joint')],
        );
        await check(
          SizedBox(width: 300, child: ListItem(dense: compact, title: const Text('Move to pick'), onPressed: () {})),
          find.byType(ListItem),
          [find.text('Move to pick')],
        );
      }
      await check(
        Card(title: const Text('Joints'), onTap: () {}, child: const Text('Body')),
        find.byType(Card),
        [find.text('Joints'), find.text('Body')],
      );
    });

    testWidgets('outside the Switch track, clear of the knob', (tester) async {
      await tester.pumpWidget(host(Switch(value: false, onChanged: (_) {})));
      await focusFirst(tester);
      final ring = focusRingRect(tester, find.byType(Switch));
      final track = tester.getRect(focusRing(find.byType(Switch)));
      expectClear(ring, track, 'track', margin: 0);
    });

    testWidgets('around the toast close icon', (tester) async {
      for (final compact in [false, true]) {
        await tester.pumpWidget(host(Toast(key: UniqueKey(), message: 'Saved', compact: compact, onClose: () {})));
        await focusFirst(tester);
        final ring = focusRingRect(tester, find.byType(Toast));
        expectClear(ring, tester.getRect(find.byIcon(PrimeIcons.close)), 'compact: $compact');
      }
    });
  });
}
