import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prime_flutter/prime_flutter.dart';

// The placeholder and the typed text must fit inside the field, whatever text
// style the surroundings set (a Dialog body sets a line height of 1.4).
void main() {
  Widget host(Widget child, {TextStyle? ambient}) {
    return PrimeApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 320,
            child: ambient == null ? child : DefaultTextStyle(style: ambient, child: child),
          ),
        ),
      ),
    );
  }

  /// Checks [text] is laid out at its full height and painted inside the field.
  void expectFits(WidgetTester tester, Finder text, {required String reason}) {
    final paragraph = tester.renderObject<RenderParagraph>(text);
    final needed = paragraph.getMaxIntrinsicHeight(paragraph.size.width);
    expect(paragraph.size.height, greaterThanOrEqualTo(needed - 0.01), reason: '$reason: clipped vertically');
    final field = tester.getRect(find.byType(Input));
    final rect = tester.getRect(text);
    expect(rect.top, greaterThan(field.top + 2), reason: '$reason: above the field');
    expect(rect.bottom, lessThan(field.bottom - 2), reason: '$reason: below the field');
    // Centred to within a pixel.
    expect((rect.center.dy - field.center.dy).abs(), lessThan(1.5), reason: '$reason: not centred');
  }

  final cases = <String, Input Function(TextEditingController)>{
    'default': (c) => Input(controller: c, placeholder: 'Program name'),
    'error': (c) => Input(controller: c, placeholder: 'Program name', state: InputState.error),
    'trailing': (c) => Input(controller: c, placeholder: 'Program name', trailing: const Icon(PrimeIcons.close)),
    'dense': (c) => Input(controller: c, placeholder: 'Program name', dense: true),
    'mono 13': (c) => Input(controller: c, placeholder: 'Program name', style: PrimeTypography.mono),
    'small 12': (c) =>
        Input(controller: c, placeholder: 'Program name', dense: true, style: PrimeTypography.bodyXSmall, state: InputState.error),
  };

  for (final ambient in [null, const TextStyle(height: 1.4), const TextStyle(height: 2, fontSize: 30)]) {
    for (final entry in cases.entries) {
      testWidgets('${entry.key} fits, ambient line height ${ambient?.height}', (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(host(entry.value(controller), ambient: ambient));
        expectFits(tester, find.text('Program name'), reason: 'placeholder');

        controller.text = 'Pick and place gripper';
        await tester.pump();
        final editable = tester.renderObject<RenderEditable>(
          find.descendant(of: find.byType(EditableText), matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Editable')),
        );
        final field = tester.getRect(find.byType(Input));
        final box = MatrixUtils.transformRect(editable.getTransformTo(null), Offset.zero & editable.size);
        expect(box.top, greaterThan(field.top + 2), reason: 'value above the field');
        expect(box.bottom, lessThan(field.bottom - 2), reason: 'value below the field');
        expect((box.center.dy - field.center.dy).abs(), lessThan(1.5), reason: 'value not centred');
      });
    }
  }

  testWidgets('the placeholder sits on the same line as typed text', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        Input(controller: controller, placeholder: 'Program name'),
        ambient: const TextStyle(height: 1.4),
      ),
    );
    final placeholder = tester.getRect(find.text('Program name'));
    final editable = tester.renderObject<RenderEditable>(
      find.descendant(of: find.byType(EditableText), matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Editable')),
    );
    final box = MatrixUtils.transformRect(editable.getTransformTo(null), Offset.zero & editable.size);
    expect(placeholder.height, closeTo(box.height, 0.5));
    expect(placeholder.top, closeTo(box.top, 0.5));
  });
}
