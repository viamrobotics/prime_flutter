import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';
import 'prime_icons.dart';
import 'tooltip.dart';

/// The grip that starts a drag in a [ReorderableList] (from
/// `package:flutter/widgets.dart`), with a grab cursor and Prime's drag icon.
///
/// ```dart
/// ReorderableList(
///   itemCount: steps.length,
///   onReorderItem: reorder,
///   proxyDecorator: DragHandle.proxyDecorator,
///   itemBuilder: (context, i) => Row(
///     key: ValueKey(steps[i].id),
///     children: [DragHandle(index: i), Expanded(child: Text(steps[i].name))],
///   ),
/// )
/// ```
///
/// A disabled handle keeps its [tooltip], so pass the reason:
/// `DragHandle(index: i, enabled: false, tooltip: "Can't reorder while running")`.
class DragHandle extends StatelessWidget {
  /// The index of the item this handle drags, as given to the list's item builder.
  final int index;

  /// Whether dragging is allowed. A disabled handle is dimmed.
  final bool enabled;

  /// Shown on hover, also while disabled, so a disabled handle can say why.
  /// Defaults to "Drag to reorder"; pass null for none.
  final String? tooltip;

  /// Replaces the icon. Defaults to [PrimeIcons.drag].
  final Widget? icon;

  const DragHandle({super.key, required this.index, this.enabled = true, this.tooltip = 'Drag to reorder', this.icon});

  /// A `proxyDecorator` for [ReorderableList] that outlines the dragged item
  /// on the page's surface, in place of a shadow.
  static Widget proxyDecorator(Widget child, int index, Animation<double> animation) {
    return Builder(
      builder: (context) {
        final theme = PrimeTheme.of(context);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceBase,
            borderRadius: BorderRadius.circular(theme.cornerRadius),
            border: Border.all(color: theme.colorScheme.textTertiary),
          ),
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = PrimeTheme.of(context).colorScheme;
    Widget grip = SizedBox(
      width: 24,
      height: 24,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(size: 20, color: enabled ? colors.iconSecondary : colors.iconDisabled),
          child: icon ?? const Icon(PrimeIcons.drag),
        ),
      ),
    );
    if (tooltip != null) {
      grip = Tooltip(message: tooltip, hoverDelay: const Duration(milliseconds: 500), child: grip);
    }
    return ReorderableDragStartListener(
      index: index,
      enabled: enabled,
      child: SelectionContainer.disabled(
        child: MouseRegion(cursor: enabled ? SystemMouseCursors.grab : SystemMouseCursors.basic, child: grip),
      ),
    );
  }
}
