import 'package:flutter/widgets.dart';
import 'package:prime_flutter/prime_flutter.dart';

import 'screens.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = PrimeTheme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Prime Flutter'),
        actions: [
          GestureDetector(
            onTap: () => Navigator.of(context).push(PrimePageRoute(builder: (_) => GlobalThemeEditor())),
            child: Container(padding: EdgeInsets.all(8), child: Icon(PrimeIcons.pencilOutline, size: 24)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 24, 24, 36),
        child: Column(
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Example Screens', style: theme.textTheme.bodyDefault.copyWith(color: theme.colorScheme.textSecondary)),
            _buildListItem(
              context: context,
              title: 'Locations',
              description: 'See example Locations screen',
              icon: PrimeIcons.viamLocalModule,
              screen: LocationsScreen(),
            ),

            _buildListItem(
              context: context,
              title: 'Theme Editor',
              description: 'Create and export custom themes',
              icon: PrimeIcons.pencilOutline, // Using pencil as a placeholder for edit
              screen: GlobalThemeEditor(),
            ),

            SizedBox(height: 16),
            Text('Component Showcase', style: theme.textTheme.bodyDefault.copyWith(color: theme.colorScheme.textSecondary)),
            _buildListItem(
              context: context,
              title: 'Adaptive Layout',
              description: 'Navigation rail, list and detail, maximum width',
              icon: PrimeIcons.viewDashboardOutline,
              screen: const AdaptiveLayoutScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'App Bar',
              description: 'Top app bars with centered or left-aligned titles',
              icon: PrimeIcons.viamFlutter,
              screen: const AppBarScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Avatar',
              description: 'User avatars',
              icon: PrimeIcons.robotOutline,
              screen: AvatarScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Badge',
              description: 'Status badges with different variants',
              icon: PrimeIcons.tagOutline,
              screen: BadgeScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Bottom Sheet',
              description: 'Modal bottom sheets',
              icon: PrimeIcons.arrowUp,
              screen: const BottomSheetScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Buttons',
              description: 'Buttons with different variants and states',
              icon: PrimeIcons.openInNew,
              screen: ButtonScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Dialog',
              description: 'Modal dialog popup',
              icon: PrimeIcons.alertOutline,
              screen: const DialogScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Dropdown',
              description: 'Single-select dropdown',
              icon: PrimeIcons.chevronDown,
              screen: const DropdownScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Expansion List Item',
              description: 'Collapsible list items',
              icon: PrimeIcons.chevronDown,
              screen: const ExpansionListItemScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Filter Pills',
              description: 'Selectable filter chips',
              icon: PrimeIcons.link,
              screen: const FilterPillScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Icons',
              description: 'Browse all available PrimeIcons',
              icon: PrimeIcons.alert,
              screen: IconsScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Input',
              description: 'Text input fields',
              icon: PrimeIcons.cardTextOutline,
              screen: const InputScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'List Item Group',
              description: 'Stacked rows in a single card',
              icon: PrimeIcons.menu,
              screen: const ListItemGroupScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'List Items',
              description: 'List items with standard and card variants',
              icon: PrimeIcons.menu,
              screen: ListItemScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Navigation Bar',
              description: 'Bottom navigation bar',
              icon: PrimeIcons.cursorMove,
              screen: NavBarScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Progress',
              description: 'Progress indicators and spinners',
              icon: PrimeIcons.syncIcon,
              screen: ProgressScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Segmented Button',
              description: 'Toggle button sets',
              icon: PrimeIcons.viamComponent,
              screen: const SegmentedButtonScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Slider',
              description: 'Selection controls',
              icon: PrimeIcons.selectionDrag,
              screen: const SliderScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Switch Toggle',
              description: 'Boolean selection',
              icon: PrimeIcons.toggleSwitchOutline,
              screen: const SwitchScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Toast',
              description: 'Floating notifications',
              icon: PrimeIcons.alert,
              screen: const ToastScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Top Tab Bar',
              description: 'Top navigation tabs',
              icon: PrimeIcons.navigationVariant, // Placeholder for tabs
              screen: TabBarScreen(),
            ),

            _buildListItem(
              context: context,
              title: 'Actions and Navigation',
              description: 'Icon buttons, menus, breadcrumbs, takeover',
              icon: PrimeIcons.menu,
              screen: const MenusScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Chart',
              description: 'Time-series lines, legend, tooltip, table',
              icon: PrimeIcons.chartLine,
              screen: const ChartScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Code Editor',
              description: 'Syntax highlighting and diff view',
              icon: PrimeIcons.codeBraces,
              screen: const CodeEditorScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Data Display',
              description: 'Tables and code snippets',
              icon: PrimeIcons.table,
              screen: const DataDisplayScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Feedback',
              description: 'Banners, notifications, pills, tooltips',
              icon: PrimeIcons.informationOutline,
              screen: const FeedbackScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Form Controls',
              description: 'Numeric inputs, radio, searchable select, time picker',
              icon: PrimeIcons.pencilOutline,
              screen: const FormControlsScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Tool Panel',
              description: 'Dense controls: panel, folder, number field, point, slider',
              icon: PrimeIcons.filterSliders,
              screen: const ToolPanelScreen(),
            ),
            _buildListItem(
              context: context,
              title: 'Workbench',
              description: 'Tree view, split panes and stacked tabs',
              icon: PrimeIcons.viewDashboardOutline,
              screen: const WorkbenchScreen(),
            ),
            // Add more showcase cards here as you develop widgets
          ],
        ),
      ),
    );
  }

  Widget _buildListItem({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required Widget screen,
  }) {
    return ListItem.card(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(description),
      trailing: Icon(PrimeIcons.chevronRight),
      onPressed: () {
        Navigator.of(context).push(PrimePageRoute(builder: (_) => screen));
      },
    );
  }
}
