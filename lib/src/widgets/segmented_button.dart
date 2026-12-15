import 'package:flutter/widgets.dart';

import '../../prime_flutter.dart';

/// A segmented button widget.
///
/// Allows users to select one or multiple options from a set.
/// The look and feel matches the Secondary Button variant.
///
/// Each segment takes keyboard focus and is chosen with Enter or Space, and
/// reports its selected state to accessibility tools. When the row is too
/// narrow, segment labels shrink and end in an ellipsis.
class SegmentedButton<T> extends StatelessWidget {
  /// The segments to display. Keys are the values, values are the labels (widgets).
  final Map<T, Widget> segments;

  /// The currently selected values.
  final Set<T> selected;

  /// Callback when selection changes.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether multiple values can be selected.
  final bool multiSelect;

  /// Whether the selection can be empty.
  /// If false, tapping the last selected item in single-select mode does nothing,
  /// and unselecting the last item in multi-select mode is prevented.
  final bool allowEmpty;

  const SegmentedButton({
    super.key,
    required this.segments,
    required this.selected,
    this.onSelectionChanged,
    this.multiSelect = false,
    this.allowEmpty = false,
    this.disabled = false,
    this.disabledSegments = const {},
    this.compact = false,
  });

  /// A 30px-tall control with 12px text, matching a [ButtonSize.compact]
  /// button, for toolbars and dense panels.
  final bool compact;

  /// Whether the whole control rejects taps.
  final bool disabled;

  /// Segments that reject taps and render dimmed, while the rest stay usable.
  final Set<T> disabledSegments;

  @override
  Widget build(BuildContext context) {
    return PrimeTheme.consumer(
      builder: (context, theme) {
        final colors = theme.colorScheme;
        final cornerRadius = theme.cornerRadius;

        return Container(
          decoration: BoxDecoration(color: colors.surfaceHighlight, borderRadius: BorderRadius.circular(cornerRadius)),
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final entry in segments.entries)
                  Flexible(
                    child: _Segment<T>(
                      value: entry.key,
                      label: entry.value,
                      isSelected: selected.contains(entry.key),
                      isFirst: entry.key == segments.keys.first,
                      isLast: entry.key == segments.keys.last,
                      disabled: disabled || onSelectionChanged == null || disabledSegments.contains(entry.key),
                      cornerRadius: cornerRadius,
                      compact: compact,
                      onTap: () => _handleTap(entry.key),
                      theme: theme,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleTap(T value) {
    if (onSelectionChanged == null || disabled || disabledSegments.contains(value)) return;

    final newSelected = Set<T>.from(selected);

    if (multiSelect) {
      if (newSelected.contains(value)) {
        if (allowEmpty || newSelected.length > 1) {
          newSelected.remove(value);
        }
      } else {
        newSelected.add(value);
      }
    } else {
      if (newSelected.contains(value)) {
        if (allowEmpty) {
          newSelected.remove(value);
        }
      } else {
        newSelected.clear();
        newSelected.add(value);
      }
    }

    if (newSelected.length != selected.length || !newSelected.containsAll(selected)) {
      onSelectionChanged!(newSelected);
    }
  }
}

class _Segment<T> extends StatefulWidget {
  final T value;
  final Widget label;
  final bool isSelected;
  final bool isFirst;
  final bool isLast;
  final bool disabled;
  final double cornerRadius;
  final bool compact;
  final VoidCallback onTap;
  final PrimeThemeData theme;

  const _Segment({
    required this.value,
    required this.label,
    required this.isSelected,
    required this.isFirst,
    required this.isLast,
    required this.disabled,
    required this.cornerRadius,
    required this.compact,
    required this.onTap,
    required this.theme,
  });

  @override
  State<_Segment<T>> createState() => _SegmentState<T>();
}

class _SegmentState<T> extends State<_Segment<T>> {
  @override
  Widget build(BuildContext context) {
    final colors = widget.theme.colorScheme;

    final background = widget.isSelected ? colors.actionNeutralBg : colors.surfaceHighlight;
    final foreground = widget.disabled ? colors.textPlaceholder : colors.textPrimary;

    // Only the outer corners are rounded.
    final radius = Radius.circular(widget.cornerRadius);
    final borderRadius = BorderRadius.horizontal(left: widget.isFirst ? radius : Radius.zero, right: widget.isLast ? radius : Radius.zero);

    return Pressable(
      onTap: widget.onTap,
      disabled: widget.disabled,
      selected: widget.isSelected,
      focusable: true,
      focusRingRadius: widget.cornerRadius,
      builder: (context, hovered, pressed) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: widget.compact
            ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: borderRadius,
          border: Border.all(color: widget.isSelected ? colors.textTertiary : colors.borderSubtle, width: 1),
        ),
        child: DefaultTextStyle(
          style: (widget.compact ? widget.theme.textTheme.bodySmall.copyWith(fontSize: 12) : widget.theme.textTheme.bodyDefault).copyWith(
            color: foreground,
            fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.normal,
            height: 1.0,
          ),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          child: widget.label,
        ),
      ),
    );
  }
}
