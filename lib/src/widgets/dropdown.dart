import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';
import '../theme/prime_theme_data.dart';
import 'field.dart';
import 'input.dart';
import 'prime_icons.dart';

/// A dropdown widget that lets the user choose a single value from a list.
///
/// Styled to match [Input] and other Prime form controls. Use [itemBuilder] to
/// customize how each option is displayed; otherwise [items] are shown using
/// [Object.toString].
///
/// Example:
///
/// ```dart
/// Dropdown<String>(
///   value: selected,
///   placeholder: 'Select an option',
///   items: ['Apple', 'Banana', 'Orange'],
///   onChanged: (v) => setState(() => selected = v),
/// )
/// ```
///
/// Inside a [Field], the field's `disabled` and `state` apply unless set here.
///
/// ## Keyboard
///
/// The trigger takes keyboard focus. Enter, Space or the down arrow opens the
/// list; the up and down arrows move through the enabled items, Home and End
/// jump to the ends, Enter or Space picks the highlighted item, and Escape
/// closes the list. Focus returns to the trigger.
class Dropdown<T> extends StatefulWidget {
  /// The currently selected value, or null if none.
  final T? value;

  /// All selectable options.
  final List<T> items;

  /// Called when the selection changes.
  final ValueChanged<T?>? onChanged;

  /// Hint text when [value] is null.
  final String? placeholder;

  /// Optional builder for each option. Defaults to [Object.toString].
  final Widget Function(T)? itemBuilder;

  /// Whether the dropdown is disabled.
  final bool disabled;

  const Dropdown({
    super.key,
    this.value,
    required this.items,
    this.onChanged,
    this.placeholder,
    this.itemBuilder,
    this.disabled = false,
    this.state = InputState.none,
    this.disabledItems = const {},
    this.dense = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// The validation state: `warn` and `error` recolor the border.
  final InputState state;

  /// Items shown dimmed that cannot be picked.
  final Set<T> disabledItems;

  /// A compact 28px-tall trigger with 32px items and 13px text, matching a
  /// dense [Input].
  final bool dense;

  /// The focus node of the trigger. One is created when null.
  final FocusNode? focusNode;

  /// Whether the trigger takes keyboard focus when first built.
  final bool autofocus;

  @override
  State<Dropdown<T>> createState() => _DropdownState<T>();
}

/// Metrics shared by the trigger and the list of a [Dropdown].
({double trigger, double item, double fontSize, double padding, double icon}) _dropdownMetrics(bool dense) {
  return dense
      ? (trigger: 28.0, item: 32.0, fontSize: 13.0, padding: 8.0, icon: 16.0)
      : (trigger: 44.0, item: 44.0, fontSize: 16.0, padding: 16.0, icon: 20.0);
}

class _DropdownState<T> extends State<Dropdown<T>> {
  static const Map<ShortcutActivator, Intent> _openShortcuts = {
    SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
    SingleActivator(LogicalKeyboardKey.arrowDown): ActivateIntent(),
  };

  final GlobalKey _triggerKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  FocusNode? _internalFocusNode;
  bool _focusHighlight = false;

  FocusNode get _focusNode => widget.focusNode ?? (_internalFocusNode ??= FocusNode(debugLabel: 'Dropdown'));

  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) {
        _open(viaKeyboard: true);
        return null;
      },
    ),
  };

  bool get _disabled => widget.disabled || (Field.maybeOf(context)?.disabled ?? false);

  void _open({bool viaKeyboard = false}) {
    if (_disabled || widget.items.isEmpty) return;
    if (_overlayEntry != null) return;

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final theme = PrimeTheme.of(context);
    final triggerBox = _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    if (triggerBox == null || !triggerBox.hasSize) return;

    final itemHeight = _dropdownMetrics(widget.dense).item;
    const maxListHeight = 280.0;
    final listHeight = (widget.items.length * itemHeight).clamp(0.0, maxListHeight);
    final triggerOrigin = triggerBox.localToGlobal(Offset.zero);
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final spaceBelow = viewportHeight - (triggerOrigin.dy + triggerBox.size.height);
    final openUpward = spaceBelow < listHeight + 4;

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) => _DropdownOverlay<T>(
        layerLink: _layerLink,
        triggerSize: triggerBox.size,
        triggerOffset: Offset.zero,
        theme: theme,
        value: widget.value,
        items: widget.items,
        disabledItems: widget.disabledItems,
        dense: widget.dense,
        showHighlight: viaKeyboard,
        itemBuilder: widget.itemBuilder,
        openUpward: openUpward,
        onSelected: (v) {
          _close();
          widget.onChanged?.call(v);
        },
        onDismiss: _close,
      ),
    );
    overlay.insert(_overlayEntry!);
    setState(() {});
  }

  void _close() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) {
      setState(() {});
      if (_focusNode.canRequestFocus) _focusNode.requestFocus();
    }
  }

  @override
  void didUpdateWidget(Dropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != null && _internalFocusNode != null) {
      _internalFocusNode!.dispose();
      _internalFocusNode = null;
    }
  }

  @override
  void dispose() {
    // Not _close(): it calls setState, which asserts once the element is gone.
    _overlayEntry?.remove();
    _overlayEntry = null;
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PrimeTheme.consumer(
      builder: (context, theme) {
        final isOpen = _overlayEntry != null;
        final hasValue = widget.value != null;
        final disabled = _disabled;
        final field = Field.maybeOf(context);
        final state = widget.state != InputState.none ? widget.state : (field?.state ?? InputState.none);
        final metrics = _dropdownMetrics(widget.dense);
        final highlighted = isOpen || _focusHighlight;
        final textStyle = widget.dense ? theme.textTheme.bodySmall.copyWith(fontSize: metrics.fontSize) : theme.textTheme.bodyDefault;

        return Semantics(
          button: true,
          enabled: !disabled,
          expanded: isOpen,
          child: CompositedTransformTarget(
            link: _layerLink,
            child: FocusableActionDetector(
              enabled: !disabled,
              focusNode: _focusNode,
              autofocus: widget.autofocus,
              shortcuts: _openShortcuts,
              actions: _actions,
              mouseCursor: disabled ? SystemMouseCursors.forbidden : SystemMouseCursors.click,
              onShowFocusHighlight: (value) => setState(() => _focusHighlight = value),
              child: GestureDetector(
                onTap: disabled ? null : _open,
                behavior: HitTestBehavior.opaque,
                child: SelectionContainer.disabled(
                  child: Container(
                    key: _triggerKey,
                    height: metrics.trigger,
                    padding: EdgeInsets.symmetric(horizontal: metrics.padding),
                    decoration: BoxDecoration(
                      color: disabled ? theme.colorScheme.surfaceHighlight : theme.colorScheme.surfaceBase,
                      borderRadius: BorderRadius.circular(theme.cornerRadius),
                      border: Border.all(
                        color: switch (state) {
                          InputState.error => theme.colorScheme.statusDangerDark,
                          InputState.warn => theme.colorScheme.statusWarningDark,
                          _ => highlighted ? theme.colorScheme.inputFocus : theme.colorScheme.borderSubtle,
                        },
                        width: highlighted ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: DefaultTextStyle(
                            style: textStyle.copyWith(
                              color: disabled
                                  ? theme.colorScheme.textPlaceholder
                                  : (hasValue ? theme.colorScheme.textPrimary : theme.colorScheme.textTertiary),
                              height: 1.25,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            child: hasValue
                                ? (widget.itemBuilder != null ? widget.itemBuilder!(widget.value as T) : Text('${widget.value}'))
                                : Text(widget.placeholder ?? ''),
                          ),
                        ),
                        Icon(PrimeIcons.chevronDown, size: metrics.icon, color: theme.colorScheme.textTertiary),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DropdownOverlay<T> extends StatefulWidget {
  final LayerLink layerLink;
  final Size triggerSize;
  final Offset triggerOffset;
  final PrimeThemeData theme;
  final T? value;
  final List<T> items;
  final Set<T> disabledItems;
  final bool dense;
  final bool showHighlight;
  final Widget Function(T)? itemBuilder;
  final bool openUpward;
  final ValueChanged<T?> onSelected;
  final VoidCallback onDismiss;

  const _DropdownOverlay({
    required this.layerLink,
    required this.triggerSize,
    required this.triggerOffset,
    required this.theme,
    required this.value,
    required this.items,
    required this.disabledItems,
    required this.dense,
    required this.showHighlight,
    required this.itemBuilder,
    required this.openUpward,
    required this.onSelected,
    required this.onDismiss,
  });

  @override
  State<_DropdownOverlay<T>> createState() => _DropdownOverlayState<T>();
}

class _DropdownOverlayState<T> extends State<_DropdownOverlay<T>> {
  static const double _maxHeight = 280;

  final ScrollController _scroll = ScrollController();
  final FocusNode _focus = FocusNode(debugLabel: 'Dropdown list');
  late int _highlight = widget.value == null ? -1 : widget.items.indexOf(widget.value as T);

  // The keyboard highlight shows once the keyboard is in use, not on a tap.
  late bool _showHighlight = widget.showHighlight;

  double get _itemHeight => _dropdownMetrics(widget.dense).item;

  bool _enabled(int index) => !widget.disabledItems.contains(widget.items[index]);

  @override
  void initState() {
    super.initState();
    if (_highlight < 0 || !_enabled(_highlight)) _highlight = _step(-1, 1);
    // Not Focus.autofocus: the overlay sits beside the route, whose scope already holds focus.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
      _reveal();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// The next enabled index after [from] in [direction], or [from] if none.
  int _step(int from, int direction) {
    for (var i = from + direction; i >= 0 && i < widget.items.length; i += direction) {
      if (_enabled(i)) return i;
    }
    return from;
  }

  void _reveal() {
    if (!mounted || !_scroll.hasClients || _highlight < 0) return;
    final top = _highlight * _itemHeight;
    final viewport = _scroll.position.viewportDimension;
    if (top < _scroll.offset) {
      _scroll.jumpTo(top);
    } else if (top + _itemHeight > _scroll.offset + viewport) {
      _scroll.jumpTo(top + _itemHeight - viewport);
    }
  }

  void _move(int index) {
    if (!_showHighlight) setState(() => _showHighlight = true);
    if (index < 0 || index == _highlight) return;
    setState(() => _highlight = index);
    _reveal();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _move(_step(_highlight, 1));
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _move(_step(_highlight, -1));
    } else if (key == LogicalKeyboardKey.home) {
      _move(_step(-1, 1));
    } else if (key == LogicalKeyboardKey.end) {
      _move(_step(widget.items.length, -1));
    } else if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter || key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent && _highlight >= 0 && _enabled(_highlight)) widget.onSelected(widget.items[_highlight]);
    } else if (key == LogicalKeyboardKey.escape || key == LogicalKeyboardKey.tab) {
      widget.onDismiss();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final listHeight = (widget.items.length * _itemHeight).clamp(0.0, _maxHeight);

    return Focus(
      focusNode: _focus,
      onKeyEvent: _onKey,
      child: Stack(
        children: [
          GestureDetector(onTap: widget.onDismiss, behavior: HitTestBehavior.opaque, child: const SizedBox.expand()),
          Positioned(
            width: widget.triggerSize.width,
            child: CompositedTransformFollower(
              link: widget.layerLink,
              showWhenUnlinked: false,
              offset: widget.openUpward ? Offset(0, -listHeight - 4) : Offset(0, widget.triggerSize.height + 4),
              child: Container(
                constraints: BoxConstraints(maxHeight: listHeight),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceBase,
                  borderRadius: BorderRadius.circular(theme.cornerRadius),
                  border: Border.all(color: theme.colorScheme.borderSubtle),
                  boxShadow: [BoxShadow(color: ui.Color.fromARGB(38, 0, 0, 0), blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(theme.cornerRadius),
                  child: ListView.builder(
                    controller: _scroll,
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: widget.items.length,
                    itemExtent: _itemHeight,
                    itemBuilder: (context, index) {
                      final item = widget.items[index];
                      return _DropdownItem<T>(
                        item: item,
                        theme: theme,
                        isSelected: item == widget.value,
                        isHighlighted: _showHighlight && index == _highlight,
                        disabled: !_enabled(index),
                        dense: widget.dense,
                        itemBuilder: widget.itemBuilder,
                        onTap: () => widget.onSelected(item),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DropdownItem<T> extends StatefulWidget {
  final T item;
  final PrimeThemeData theme;
  final bool isSelected;
  final bool isHighlighted;
  final bool disabled;
  final bool dense;
  final Widget Function(T)? itemBuilder;
  final VoidCallback onTap;

  const _DropdownItem({
    required this.item,
    required this.theme,
    required this.isSelected,
    required this.isHighlighted,
    required this.disabled,
    required this.dense,
    required this.itemBuilder,
    required this.onTap,
  });

  @override
  State<_DropdownItem<T>> createState() => _DropdownItemState<T>();
}

class _DropdownItemState<T> extends State<_DropdownItem<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final colors = theme.colorScheme;
    final metrics = _dropdownMetrics(widget.dense);
    final active = !widget.disabled && (_hovered || widget.isHighlighted);
    final bg = widget.isSelected ? colors.actionPrimaryBg : (active ? colors.surfaceHighlight : colors.surfaceBase);
    final fg = widget.disabled ? colors.textPlaceholder : (widget.isSelected ? colors.actionPrimaryFg : colors.textPrimary);
    final textStyle = widget.dense ? theme.textTheme.bodySmall.copyWith(fontSize: metrics.fontSize) : theme.textTheme.bodyDefault;

    return Semantics(
      button: true,
      enabled: !widget.disabled,
      selected: widget.isSelected,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        cursor: widget.disabled ? SystemMouseCursors.forbidden : SystemMouseCursors.click,
        child: GestureDetector(
          onTap: widget.disabled ? null : widget.onTap,
          behavior: HitTestBehavior.opaque,
          child: SelectionContainer.disabled(
            child: Container(
              height: metrics.item,
              padding: EdgeInsets.symmetric(horizontal: metrics.padding),
              color: bg,
              alignment: Alignment.centerLeft,
              child: DefaultTextStyle(
                style: textStyle.copyWith(color: fg, height: 1.25),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: widget.itemBuilder != null ? widget.itemBuilder!(widget.item) : Text('${widget.item}'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- Multi-select dropdown ---

/// A dropdown that lets the user choose multiple values from a list.
///
/// Styled like [Dropdown]. The trigger shows the selected count or labels.
/// Tap an option to toggle; tap outside to close.
///
/// Example:
///
/// ```dart
/// MultiDropdown<String>(
///   value: selected,
///   placeholder: 'Select fruits',
///   items: ['Apple', 'Banana', 'Orange'],
///   onChanged: (v) => setState(() => selected = v),
/// )
/// ```
class MultiDropdown<T> extends StatefulWidget {
  /// Currently selected values.
  final List<T> value;

  /// All selectable options.
  final List<T> items;

  /// Called when the selection changes.
  final ValueChanged<List<T>>? onChanged;

  /// Hint text when [value] is empty.
  final String? placeholder;

  /// Optional builder for each option. Defaults to [Object.toString].
  final Widget Function(T)? itemBuilder;

  /// Max number of selected labels to show in the trigger before summing as "N selected".
  final int maxVisibleLabels;

  /// Whether the dropdown is disabled.
  final bool disabled;

  const MultiDropdown({
    super.key,
    this.value = const [],
    required this.items,
    this.onChanged,
    this.placeholder,
    this.itemBuilder,
    this.maxVisibleLabels = 3,
    this.disabled = false,
  });

  @override
  State<MultiDropdown<T>> createState() => _MultiDropdownState<T>();
}

class _MultiDropdownState<T> extends State<MultiDropdown<T>> {
  final GlobalKey _triggerKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();

  void _open() {
    if (widget.disabled || widget.items.isEmpty) return;
    if (_overlayEntry != null) return;

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final theme = PrimeTheme.of(context);
    final triggerBox = _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    if (triggerBox == null || !triggerBox.hasSize) return;

    const itemHeight = 44.0;
    const maxListHeight = 280.0;
    final listHeight = (widget.items.length * itemHeight).clamp(0.0, maxListHeight);
    final triggerOrigin = triggerBox.localToGlobal(Offset.zero);
    final viewportHeight = MediaQuery.sizeOf(context).height;
    final spaceBelow = viewportHeight - (triggerOrigin.dy + triggerBox.size.height);
    final openUpward = spaceBelow < listHeight + 4;

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) => _MultiDropdownOverlay<T>(
        layerLink: _layerLink,
        triggerSize: triggerBox.size,
        theme: theme,
        value: List<T>.from(widget.value),
        items: widget.items,
        itemBuilder: widget.itemBuilder,
        openUpward: openUpward,
        onChanged: (v) {
          widget.onChanged?.call(v);
          if (mounted) setState(() {});
        },
        onDismiss: _close,
      ),
    );
    overlay.insert(_overlayEntry!);
  }

  void _close() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    // Not _close(): it calls setState, which asserts once the element is gone.
    _overlayEntry?.remove();
    _overlayEntry = null;
    super.dispose();
  }

  Widget _triggerContent(PrimeThemeData theme) {
    final selected = widget.value;
    if (selected.isEmpty) {
      return Text(widget.placeholder ?? '');
    }
    if (widget.itemBuilder != null) {
      return Text('${selected.length} selected');
    }
    final n = widget.maxVisibleLabels;
    if (selected.length <= n) {
      return Text(selected.map((t) => '$t').join(', '), overflow: TextOverflow.ellipsis);
    }
    return Text('${selected.length} selected');
  }

  @override
  Widget build(BuildContext context) {
    return PrimeTheme.consumer(
      builder: (context, theme) {
        final isOpen = _overlayEntry != null;
        final hasValue = widget.value.isNotEmpty;

        return CompositedTransformTarget(
          link: _layerLink,
          child: GestureDetector(
            onTap: widget.disabled ? null : _open,
            behavior: HitTestBehavior.opaque,
            child: MouseRegion(
              cursor: widget.disabled ? SystemMouseCursors.forbidden : SystemMouseCursors.click,
              child: SelectionContainer.disabled(
                child: Container(
                  key: _triggerKey,
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceBase,
                    borderRadius: BorderRadius.circular(theme.cornerRadius),
                    border: Border.all(
                      color: isOpen ? theme.colorScheme.inputFocus : theme.colorScheme.borderSubtle,
                      width: isOpen ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: DefaultTextStyle(
                          style: theme.textTheme.bodyDefault.copyWith(
                            color: hasValue ? theme.colorScheme.textPrimary : theme.colorScheme.textTertiary,
                            height: 1.25,
                          ),
                          child: _triggerContent(theme),
                        ),
                      ),
                      Icon(PrimeIcons.chevronDown, size: 20, color: theme.colorScheme.textTertiary),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MultiDropdownOverlay<T> extends StatefulWidget {
  final LayerLink layerLink;
  final Size triggerSize;
  final PrimeThemeData theme;
  final List<T> value;
  final List<T> items;
  final Widget Function(T)? itemBuilder;
  final bool openUpward;
  final ValueChanged<List<T>> onChanged;
  final VoidCallback onDismiss;

  const _MultiDropdownOverlay({
    required this.layerLink,
    required this.triggerSize,
    required this.theme,
    required this.value,
    required this.items,
    required this.itemBuilder,
    required this.openUpward,
    required this.onChanged,
    required this.onDismiss,
  });

  @override
  State<_MultiDropdownOverlay<T>> createState() => _MultiDropdownOverlayState<T>();
}

class _MultiDropdownOverlayState<T> extends State<_MultiDropdownOverlay<T>> {
  static const double _maxHeight = 280;
  static const double _itemHeight = 44;

  late List<T> _selection;

  @override
  void initState() {
    super.initState();
    _selection = List<T>.from(widget.value);
  }

  void _toggle(T item) {
    setState(() {
      if (_selection.contains(item)) {
        _selection.remove(item);
      } else {
        _selection.add(item);
      }
      widget.onChanged(List<T>.from(_selection));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final listHeight = (widget.items.length * _itemHeight).clamp(0.0, _maxHeight);

    return Stack(
      children: [
        GestureDetector(onTap: widget.onDismiss, behavior: HitTestBehavior.opaque, child: const SizedBox.expand()),
        Positioned(
          width: widget.triggerSize.width,
          child: CompositedTransformFollower(
            link: widget.layerLink,
            showWhenUnlinked: false,
            offset: widget.openUpward ? Offset(0, -listHeight - 4) : Offset(0, widget.triggerSize.height + 4),
            child: Container(
              constraints: BoxConstraints(maxHeight: listHeight),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceBase,
                borderRadius: BorderRadius.circular(theme.cornerRadius),
                border: Border.all(color: theme.colorScheme.borderSubtle),
                boxShadow: [BoxShadow(color: ui.Color.fromARGB(38, 0, 0, 0), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(theme.cornerRadius),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: widget.items.length,
                  itemBuilder: (context, index) {
                    final item = widget.items[index];
                    final isSelected = _selection.contains(item);
                    return _MultiDropdownItem<T>(
                      item: item,
                      theme: theme,
                      isSelected: isSelected,
                      itemBuilder: widget.itemBuilder,
                      onTap: () => _toggle(item),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MultiDropdownItem<T> extends StatefulWidget {
  final T item;
  final PrimeThemeData theme;
  final bool isSelected;
  final Widget Function(T)? itemBuilder;
  final VoidCallback onTap;

  const _MultiDropdownItem({
    required this.item,
    required this.theme,
    required this.isSelected,
    required this.itemBuilder,
    required this.onTap,
  });

  @override
  State<_MultiDropdownItem<T>> createState() => _MultiDropdownItemState<T>();
}

class _MultiDropdownItemState<T> extends State<_MultiDropdownItem<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final colors = theme.colorScheme;
    final bg = _hovered ? colors.surfaceHighlight : colors.surfaceBase;
    final fg = colors.textPrimary;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: SelectionContainer.disabled(
          child: Container(
            height: _MultiDropdownOverlayState._itemHeight,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            color: bg,
            child: Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: widget.isSelected
                      ? Icon(PrimeIcons.checkboxMarked, size: 20, color: colors.actionPrimaryBg)
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: colors.borderSubtle),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DefaultTextStyle(
                    style: theme.textTheme.bodyDefault.copyWith(color: fg, height: 1.25),
                    child: widget.itemBuilder != null ? widget.itemBuilder!(widget.item) : Text('${widget.item}'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The former name of [Dropdown].
@Deprecated('Use Dropdown instead. Run `dart fix --apply` to migrate.')
typedef PrimeDropdown<T> = Dropdown<T>;

/// The former name of [MultiDropdown].
@Deprecated('Use MultiDropdown instead. Run `dart fix --apply` to migrate.')
typedef PrimeMultiDropdown<T> = MultiDropdown<T>;
