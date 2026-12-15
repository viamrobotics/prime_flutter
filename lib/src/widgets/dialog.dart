import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';
import 'button.dart';
import 'pressable.dart';
import 'prime_icons.dart';

/// A single action button for [Dialog]. When pressed, the dialog closes
/// and [Dialog.show] returns [value], unless [onPressed] is set.
///
/// Pass actions to [Dialog.show] for a fixed set, or put a [DialogActions] at
/// the end of the dialog's content for actions that follow the content's
/// state, such as a Save that is disabled until a form is valid.
class DialogAction<T> {
  /// The button label.
  final Widget label;

  /// The value returned when this action is pressed.
  final T? value;

  /// Button variant. Defaults to [ButtonVariant.secondary].
  final ButtonVariant variant;

  /// Dims the button and ignores taps and Enter.
  final bool disabled;

  /// Shows a spinner on the button and ignores taps and Enter, without
  /// dimming it, for example while a save is in flight.
  final bool loading;

  /// Called instead of closing the dialog with [value]. The dialog stays
  /// open; close it with [Dialog.close] when the work is done.
  final VoidCallback? onPressed;

  const DialogAction({
    required this.label,
    this.value,
    this.variant = ButtonVariant.secondary,
    this.disabled = false,
    this.loading = false,
    this.onPressed,
  });

  /// Whether Enter can activate this action: primary, danger and success
  /// actions can, outline and neutral ones cannot.
  bool get _canBeDefault =>
      !disabled && !loading && (variant == ButtonVariant.primary || variant == ButtonVariant.danger || variant == ButtonVariant.success);

  void _press(void Function(T? result) close) {
    if (disabled || loading) return;
    final onPressed = this.onPressed;
    if (onPressed != null) {
      onPressed();
    } else {
      close(value);
    }
  }
}

/// The last action Enter can press: an enabled primary, danger or success one.
DialogAction<T>? _defaultActionOf<T>(List<DialogAction<T>>? actions) {
  final candidates = actions?.where((a) => a._canBeDefault);
  return candidates == null || candidates.isEmpty ? null : candidates.last;
}

/// A dialog's action buttons, drawn by its content, for actions that follow
/// the content's state.
///
/// Put it last in the `child` of [Dialog.show]. It lays the buttons out like
/// the dialog's own actions, compact when the dialog is, and Enter presses
/// its last enabled primary, danger or success action, as for the dialog's
/// own actions. Because it rebuilds with the content, `disabled` and
/// `loading` can follow the form:
///
/// ```dart
/// Column(
///   mainAxisSize: MainAxisSize.min,
///   crossAxisAlignment: CrossAxisAlignment.stretch,
///   children: [
///     Input(controller: name, onChanged: (_) => setState(() {})),
///     DialogActions<String>(
///       actions: [
///         const DialogAction(label: Text('Cancel')),
///         DialogAction(
///           label: const Text('Rename'),
///           variant: ButtonVariant.primary,
///           disabled: name.text.trim().isEmpty,
///           loading: saving,
///           onPressed: save, // calls Dialog.close(context, name.text) when done
///         ),
///       ],
///     ),
///   ],
/// )
/// ```
///
/// An action without `onPressed` closes the dialog with its `value`.
class DialogActions<T> extends StatefulWidget {
  /// The buttons, in order from left to right.
  final List<DialogAction<T>> actions;

  const DialogActions({super.key, required this.actions});

  @override
  State<DialogActions<T>> createState() => _DialogActionsState<T>();
}

class _DialogActionsState<T> extends State<DialogActions<T>> {
  _DialogScope? _scope;

  @override
  void dispose() {
    final registry = _scope?.contentActions;
    if (registry != null && identical(registry.owner, this)) {
      registry.owner = null;
      registry.defaultPress = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = _scope = context.getInheritedWidgetOfExactType<_DialogScope>();
    void close(T? result) => scope != null ? scope.close(result) : null;

    final defaultAction = _defaultActionOf(widget.actions);
    if (scope != null) {
      scope.contentActions
        ..owner = this
        ..defaultPress = defaultAction == null ? null : () => defaultAction._press(close);
    }

    final compact = scope?.compact ?? false;
    return Padding(
      padding: EdgeInsets.only(top: compact ? 12 : 16),
      child: _ActionRow<T>(actions: widget.actions, compact: compact, close: close),
    );
  }
}

/// Where [DialogActions] tells the dialog what Enter should press.
class _ContentActions {
  Object? owner;
  VoidCallback? defaultPress;
}

class _ActionRow<T> extends StatelessWidget {
  final List<DialogAction<T>> actions;
  final bool compact;
  final void Function(T? result) close;

  const _ActionRow({super.key, required this.actions, required this.compact, required this.close});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        for (int i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Flexible(
            child: Button(
              label: actions[i].label,
              variant: actions[i].variant,
              disabled: actions[i].disabled,
              loading: actions[i].loading,
              size: compact ? ButtonSize.compact : ButtonSize.medium,
              onPressed: () => actions[i]._press(close),
            ),
          ),
        ],
      ],
    );
  }
}

/// A dialog popup that can show a title, content, and optional actions.
///
/// Use [Dialog.show] to display the dialog. It returns a [Future] that
/// completes with the result when the dialog is dismissed (e.g. by tapping
/// an action or the barrier).
///
/// Example:
///
/// ```dart
/// final result = await Dialog.show<bool>(
///   context: context,
///   title: const Text('Confirm'),
///   child: const Text('Are you sure?'),
///   actions: [
///     DialogAction<bool>(label: const Text('Cancel'), value: false),
///     DialogAction<bool>(label: const Text('OK'), value: true, variant: ButtonVariant.primary),
///   ],
/// );
/// ```
///
/// ## Keyboard and accessibility
///
/// The dialog takes focus when it opens, keeps Tab inside itself, and gives
/// focus back to what had it when it closes. Escape closes it (returning
/// null) unless neither the barrier nor a close button could. Enter, while
/// focus is not in a text field, presses the last enabled primary, danger or
/// success action. The dialog is announced as a dialog, named by
/// [semanticLabel], and hides the page below from accessibility tools.
///
/// ## Compact
///
/// `compact: true` gives a dialog for dense desktop layouts: a 14px title,
/// 13px content, compact buttons and 16px padding instead of 18px, 16px,
/// 44px buttons and 20px padding.
class Dialog {
  Dialog._();

  /// Closes the [Dialog] that [context] is inside, so that [show] returns
  /// [result]. Use it from the dialog's content, for example to close a form
  /// once it validates:
  ///
  /// ```dart
  /// Input(onSubmit: (name) {
  ///   if (name.isEmpty) return setState(() => error = true);
  ///   Dialog.close(context, name);
  /// })
  /// ```
  ///
  /// Returns false when [context] is not inside a dialog.
  static bool close<T>(BuildContext context, [T? result]) {
    final scope = context.getInheritedWidgetOfExactType<_DialogScope>();
    if (scope == null) return false;
    scope.close(result);
    return true;
  }

  /// Shows a dialog with the given [title], [child] content, and optional [actions].
  ///
  /// [showCloseButton] defaults to false when [actions] is provided (e.g. Cancel/OK),
  /// and true when there are no actions, so users can dismiss via the X.
  /// Set explicitly to override.
  ///
  /// [barrierDismissible] controls whether tapping the barrier closes the dialog (returns null).
  ///
  /// [width] is the dialog's largest width, 400 by default; it still leaves a
  /// 24px margin on narrow screens. [maxHeight] defaults to 500.
  ///
  /// [semanticLabel] names the dialog for screen readers; pass the title's text.
  ///
  /// [compact] shows the smaller dialog described under "Compact" above.
  ///
  /// [actions] are fixed while the dialog is open. For actions that follow
  /// the content's state, put a [DialogActions] in [child] instead.
  static Future<T?> show<T>({
    required BuildContext context,
    Widget? title,
    required Widget child,
    List<DialogAction<T>>? actions,
    bool? showCloseButton,
    bool barrierDismissible = true,
    Color? barrierColor,
    double width = 400,
    double maxHeight = 500,
    String? semanticLabel,
    bool compact = false,
  }) {
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return Future<T?>.value(null);

    final hasActions = actions != null && actions.isNotEmpty;
    final showX = showCloseButton ?? !hasActions;

    final completer = Completer<T?>();
    final themes = InheritedTheme.capture(from: context, to: overlay.context);
    final previousFocus = FocusManager.instance.primaryFocus;
    final contentActions = _ContentActions();
    late OverlayEntry entry;

    void dismiss([T? result]) {
      if (!completer.isCompleted) {
        entry.remove();
        completer.complete(result);
        if (previousFocus != null && previousFocus.context != null && previousFocus.canRequestFocus) {
          previousFocus.requestFocus();
        }
      }
    }

    entry = OverlayEntry(
      builder: (overlayContext) => themes.wrap(
        _DialogOverlay<T>(
          title: title,
          actions: actions,
          showCloseButton: showX,
          barrierDismissible: barrierDismissible,
          barrierColor: barrierColor,
          width: width,
          maxHeight: maxHeight,
          semanticLabel: semanticLabel,
          compact: compact,
          contentActions: contentActions,
          onDismiss: dismiss,
          child: _DialogScope(close: (result) => dismiss(result as T?), compact: compact, contentActions: contentActions, child: child),
        ),
      ),
    );
    overlay.insert(entry);
    return completer.future;
  }
}

class _DialogScope extends InheritedWidget {
  final void Function(Object? result) close;
  final bool compact;
  final _ContentActions contentActions;

  const _DialogScope({required this.close, required this.compact, required this.contentActions, required super.child});

  @override
  bool updateShouldNotify(_DialogScope oldWidget) => compact != oldWidget.compact;
}

/// Moves focus into the dialog when it opens. `FocusScope.autofocus` would not:
/// the overlay entry sits beside the route, whose scope already holds focus.
class _DialogFocus extends StatefulWidget {
  final Widget child;

  const _DialogFocus({required this.child});

  @override
  State<_DialogFocus> createState() => _DialogFocusState();
}

class _DialogFocusState extends State<_DialogFocus> {
  final FocusScopeNode _node = FocusScopeNode(debugLabel: 'Dialog');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _node.requestFocus();
    });
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FocusScope(node: _node, child: widget.child);
}

class _DialogOverlay<T> extends StatelessWidget {
  final Widget? title;
  final Widget child;
  final List<DialogAction<T>>? actions;
  final bool showCloseButton;
  final bool barrierDismissible;
  final Color? barrierColor;
  final double width;
  final double maxHeight;
  final String? semanticLabel;
  final bool compact;
  final _ContentActions contentActions;
  final void Function([T? result]) onDismiss;

  const _DialogOverlay({
    this.title,
    required this.child,
    this.actions,
    required this.showCloseButton,
    required this.barrierDismissible,
    this.barrierColor,
    required this.width,
    required this.maxHeight,
    this.semanticLabel,
    required this.compact,
    required this.contentActions,
    required this.onDismiss,
  });

  Map<ShortcutActivator, VoidCallback> _bindings(BuildContext context) {
    return {if (barrierDismissible || showCloseButton) const SingleActivator(LogicalKeyboardKey.escape): () => onDismiss()};
  }

  /// Enter presses the default action of [actions], or else of a
  /// [DialogActions] in the content. Read on each key press, because the
  /// content's actions change as it rebuilds.
  KeyEventResult _handleEnter(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    if (event is! KeyDownEvent || (key != LogicalKeyboardKey.enter && key != LogicalKeyboardKey.numpadEnter)) {
      return KeyEventResult.ignored;
    }
    if (HardwareKeyboard.instance.isShiftPressed ||
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isAltPressed ||
        HardwareKeyboard.instance.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final defaultAction = _defaultActionOf(actions);
    final VoidCallback? press = defaultAction != null ? () => defaultAction._press(onDismiss) : contentActions.defaultPress;
    if (press == null) return KeyEventResult.ignored;
    // Enter in a text field belongs to the field.
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused != null && (focused.widget is EditableText || focused.findAncestorWidgetOfExactType<EditableText>() != null)) {
      return KeyEventResult.handled;
    }
    press();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return PrimeTheme.consumer(
      builder: (context, theme) {
        final colors = theme.colorScheme;
        final barrier = barrierColor ?? ui.Color.fromARGB(128, 0, 0, 0);

        final pad = compact ? 16.0 : 20.0;
        return CallbackShortcuts(
          bindings: _bindings(context),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: _handleEnter,
            child: _DialogFocus(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: barrierDismissible ? () => onDismiss() : null,
                      behavior: HitTestBehavior.opaque,
                      child: Container(color: barrier),
                    ),
                  ),
                  BlockSemantics(
                    child: Center(
                      child: Semantics(
                        scopesRoute: true,
                        namesRoute: semanticLabel != null,
                        explicitChildNodes: true,
                        role: SemanticsRole.dialog,
                        label: semanticLabel,
                        child: GestureDetector(
                          onTap: () {}, // block tap from closing when tapping dialog
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            constraints: BoxConstraints(maxWidth: width, maxHeight: maxHeight),
                            decoration: BoxDecoration(
                              color: colors.surfaceBase,
                              borderRadius: BorderRadius.circular(theme.cornerRadius),
                              border: Border.all(color: colors.borderSubtle),
                              boxShadow: [BoxShadow(color: ui.Color.fromARGB(38, 0, 0, 0), blurRadius: 24, offset: const Offset(0, 8))],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Header: title + optional close
                                Padding(
                                  padding: EdgeInsets.fromLTRB(pad, pad, showCloseButton ? (compact ? 10 : 12) : pad, 0),
                                  child: Row(
                                    children: [
                                      if (title != null) ...[
                                        Expanded(
                                          child: DefaultTextStyle(
                                            style: theme.textTheme.bodyDefault.copyWith(
                                              fontWeight: FontWeight.w600,
                                              fontSize: compact ? 14 : 18,
                                              color: colors.textPrimary,
                                            ),
                                            child: title!,
                                          ),
                                        ),
                                        if (showCloseButton) const SizedBox(width: 8),
                                      ],
                                      if (showCloseButton)
                                        Pressable(
                                          onTap: () => onDismiss(),
                                          semanticLabel: 'Close',
                                          focusable: true,
                                          builder: (context, hovered, pressed) => Padding(
                                            padding: EdgeInsets.all(compact ? 6 : 8),
                                            child: Icon(PrimeIcons.close, size: compact ? 16 : 20, color: colors.textTertiary),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                // Content
                                Flexible(
                                  child: SingleChildScrollView(
                                    padding: EdgeInsets.fromLTRB(pad, compact ? 12 : 16, pad, 0),
                                    child: DefaultTextStyle(
                                      style: (compact ? theme.textTheme.bodyCompact : theme.textTheme.bodyDefault).copyWith(
                                        color: colors.textPrimary,
                                        height: 1.4,
                                      ),
                                      child: child,
                                    ),
                                  ),
                                ),
                                // Actions
                                if (actions != null && actions!.isNotEmpty) ...[
                                  SizedBox(height: compact ? 12 : 16),
                                  Padding(
                                    padding: EdgeInsets.fromLTRB(pad, 0, pad, pad),
                                    child: _ActionRow<T>(actions: actions!, compact: compact, close: onDismiss),
                                  ),
                                ] else
                                  SizedBox(height: pad),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The former name of [Dialog].
@Deprecated('Use Dialog instead. Run `dart fix --apply` to migrate.')
typedef PrimeDialog = Dialog;

/// The former name of [DialogAction].
@Deprecated('Use DialogAction instead. Run `dart fix --apply` to migrate.')
typedef PrimeDialogAction<T> = DialogAction<T>;
