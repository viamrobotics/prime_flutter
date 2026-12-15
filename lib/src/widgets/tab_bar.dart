import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/prime_theme.dart';
import 'pressable.dart';

/// How a [TabBar] lays out its tabs when they fit in its width.
enum TabBarAlignment {
  /// Tabs start at the leading edge, the default.
  start,

  /// Tabs are centered.
  center,
}

/// A tab bar widget. Used to display a tab bar. Scrolls horizontally if there are too many tabs.
///
/// Typically used in the [Scaffold] in the [AppBar.bottom] property.
///
/// An item can hold an [Icon] beside its text. Icons follow the tab's text
/// color and are 16px:
///
/// ```dart
/// TabBar(
///   items: const [
///     Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.robotOutline), Text('Robot')]),
///     Text('Logs'),
///   ],
///   selectedIndex: index,
///   onDestinationSelected: (i) => setState(() => index = i),
/// )
/// ```
///
/// Each tab takes keyboard focus. Enter or Space selects it, and the left and
/// right arrow keys select the neighbouring tab. Tabs report their selected
/// state to accessibility tools.
class TabBar extends StatelessWidget implements PreferredSizeWidget {
  /// The list of tabs to display in the tab bar.
  final List<Widget> items;

  /// The currently selected tab index.
  final int selectedIndex;

  /// The callback to be called when a tab is selected.
  final ValueChanged<int> onDestinationSelected;

  /// Where the tabs sit when they fit in the bar's width.
  final TabBarAlignment alignment;

  /// The text style of the tabs, before the selected and unselected colors are
  /// applied. Defaults to the theme's monospace `label` style. Pass, for
  /// example, `theme.textTheme.bodySmall` for the sentence-case tabs of Prime
  /// for the web.
  final TextStyle? labelStyle;

  const TabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.alignment = TabBarAlignment.start,
    this.labelStyle,
  });

  @override
  Size get preferredSize => const Size.fromHeight(44);

  void _selectNeighbour(int delta) {
    final index = selectedIndex + delta;
    if (index < 0 || index >= items.length) return;
    onDestinationSelected(index);
    if (delta > 0) {
      primaryFocus?.nextFocus();
    } else {
      primaryFocus?.previousFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PrimeTheme.consumer(
      builder: (context, theme) {
        final baseStyle = labelStyle ?? theme.textTheme.label.copyWith(fontWeight: FontWeight.w400, letterSpacing: 1.0);

        final tabs = <Widget>[
          for (var index = 0; index < items.length; index++)
            Padding(
              padding: EdgeInsets.only(right: index == items.length - 1 ? 0 : 24),
              child: Semantics(
                container: true,
                role: SemanticsRole.tab,
                child: Pressable(
                  onTap: () => onDestinationSelected(index),
                  selected: index == selectedIndex,
                  focusable: true,
                  focusRingRadius: theme.cornerRadius / 2,
                  builder: (context, hovered, pressed) {
                    final isSelected = index == selectedIndex;
                    final color = isSelected ? theme.colorScheme.textPrimary : theme.colorScheme.textTertiary;
                    return Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: isSelected ? theme.colorScheme.textPrimary : const Color(0x00000000), width: 2),
                        ),
                      ),
                      child: IconTheme.merge(
                        data: IconThemeData(color: color, size: 16),
                        child: DefaultTextStyle(
                          style: baseStyle.copyWith(color: color),
                          child: items[index],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
        ];

        return SizedBox(
          height: 44,
          child: Stack(
            children: [
              Shortcuts(
                shortcuts: const {
                  SingleActivator(LogicalKeyboardKey.arrowLeft): _NeighbourIntent(-1),
                  SingleActivator(LogicalKeyboardKey.arrowRight): _NeighbourIntent(1),
                },
                child: Actions(
                  actions: {_NeighbourIntent: CallbackAction<_NeighbourIntent>(onInvoke: (intent) => _selectNeighbour(intent.delta))},
                  child: FocusTraversalGroup(
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: constraints.hasBoundedWidth ? (constraints.maxWidth - 32).clamp(0.0, double.infinity) : 0,
                          ),
                          child: Row(
                            mainAxisAlignment: alignment == TabBarAlignment.center ? MainAxisAlignment.center : MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: tabs,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // left fade edge
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 22,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [theme.colorScheme.surfaceOffset, theme.colorScheme.surfaceOffset.withAlpha(0)],
                      ),
                    ),
                  ),
                ),
              ),
              // right fade edge
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 24,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        colors: [theme.colorScheme.surfaceOffset, theme.colorScheme.surfaceOffset.withAlpha(0)],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NeighbourIntent extends Intent {
  final int delta;

  const _NeighbourIntent(this.delta);
}
