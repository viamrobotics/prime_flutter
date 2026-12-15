import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prime_flutter/prime_flutter.dart';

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
      final ring = find.descendant(
        of: find.byType(Pressable),
        matching: find.byWidgetPredicate((w) => w is DecoratedBox && w.position == DecorationPosition.foreground),
      );
      expect(ring, findsOneWidget);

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
      expect(tester.getSemantics(find.text('Run')).flagsCollection.isSelected, Tristate.isTrue);
      expect(tester.getSemantics(find.text('Logs')).flagsCollection.isSelected, Tristate.isFalse);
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
}
