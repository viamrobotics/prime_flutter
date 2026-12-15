import 'package:flutter/widgets.dart';
import 'package:prime_flutter/prime_flutter.dart';

import 'showcase.dart';

/// Compact sizes, extra states, and keyboard support for web and desktop apps.
class WebDesktopScreen extends StatelessWidget {
  const WebDesktopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShowcasePage(
      title: 'Web and Desktop',
      description: 'Compact sizes, extra states and keyboard support. Press Tab to move focus, Enter or Space to press.',
      sections: [
        ShowcaseSection(title: 'Button', description: 'Medium and compact sizes, loading, selected and disabled.', child: ButtonStates()),
        ShowcaseSection(
          title: 'Dropdown',
          description: 'Error state from a Field, a disabled item, and the dense size.',
          child: DropdownStates(),
        ),
        ShowcaseSection(title: 'Segmented button and tabs', child: SegmentAndTabStates()),
        ShowcaseSection(
          title: 'Lists',
          description: 'Selected, accented and dense list items, and a reorderable list.',
          child: ListStates(),
        ),
        ShowcaseSection(title: 'Progress, pills and cards', child: SurfaceStates()),
        ShowcaseSection(title: 'Dialog and toast', child: OverlayStates()),
        ShowcaseSection(title: 'Type scale', description: 'The compact sizes and the monospace body style.', child: TypeScale()),
      ],
    );
  }
}

class ButtonStates extends StatefulWidget {
  const ButtonStates({super.key});

  @override
  State<ButtonStates> createState() => _ButtonStatesState();
}

class _ButtonStatesState extends State<ButtonStates> {
  bool _snap = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Button(label: const Text('Medium'), variant: ButtonVariant.primary, onPressed: () {}),
            Button(label: const Text('Loading'), loading: true, onPressed: () {}),
            Button(
              label: const Text('Snap'),
              icon: const Icon(PrimeIcons.magnet),
              selected: _snap,
              onPressed: () => setState(() => _snap = !_snap),
            ),
            Button(label: const Text('Disabled'), disabled: true, onPressed: () {}),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Button(label: const Text('Compact'), size: ButtonSize.compact, variant: ButtonVariant.primary, onPressed: () {}),
            Button(label: const Text('Loading'), size: ButtonSize.compact, loading: true, onPressed: () {}),
            Button(
              label: const Text('Snap'),
              size: ButtonSize.compact,
              icon: const Icon(PrimeIcons.magnet),
              selected: _snap,
              onPressed: () => setState(() => _snap = !_snap),
            ),
            Button(label: const Text('Disabled'), size: ButtonSize.compact, disabled: true, onPressed: () {}),
          ],
        ),
        SizedBox(
          width: 180,
          child: Button(icon: const Icon(PrimeIcons.plus), label: const Text('Add waypoint at current pose'), onPressed: () {}),
        ),
        const Row(
          spacing: 8,
          children: [
            IconButton(icon: Icon(PrimeIcons.trashCanOutline), label: 'Delete (disabled, still has a tooltip)', disabled: true),
            IconButton(icon: Icon(PrimeIcons.refresh), label: 'Refresh', variant: IconButtonVariant.secondary),
          ],
        ),
      ],
    );
  }
}

class DropdownStates extends StatefulWidget {
  const DropdownStates({super.key});

  @override
  State<DropdownStates> createState() => _DropdownStatesState();
}

class _DropdownStatesState extends State<DropdownStates> {
  String? _motion = 'Joint';
  String? _frame;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        SizedBox(
          width: 280,
          child: Field(
            state: _frame == null ? InputState.error : InputState.none,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                const Label(label: Text('Reference frame'), required: true),
                Dropdown<String>(
                  value: _frame,
                  placeholder: 'Choose a frame',
                  items: const ['world', 'base', 'tool'],
                  onChanged: (v) => setState(() => _frame = v),
                ),
                if (_frame == null) const Hint(child: Text('Pick a frame to continue.')),
              ],
            ),
          ),
        ),
        SizedBox(
          width: 200,
          child: Label(
            label: const Text('Motion'),
            child: Dropdown<String>(
              value: _motion,
              dense: true,
              items: const ['Joint', 'Linear', 'Arc'],
              disabledItems: const {'Arc'},
              onChanged: (v) => setState(() => _motion = v),
            ),
          ),
        ),
      ],
    );
  }
}

class SegmentAndTabStates extends StatefulWidget {
  const SegmentAndTabStates({super.key});

  @override
  State<SegmentAndTabStates> createState() => _SegmentAndTabStatesState();
}

class _SegmentAndTabStatesState extends State<SegmentAndTabStates> {
  Set<String> _space = {'joint'};
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        SegmentedButton<String>(
          segments: const {'joint': Text('Joint'), 'cartesian': Text('Cartesian'), 'tool': Text('Tool')},
          selected: _space,
          disabledSegments: const {'tool'},
          onSelectionChanged: (v) => setState(() => _space = v),
        ),
        SizedBox(
          width: 260,
          child: SegmentedButton<String>(
            segments: const {'joint': Text('Joint positions'), 'cartesian': Text('End effector pose'), 'tool': Text('Tool frame')},
            selected: _space,
            onSelectionChanged: (v) => setState(() => _space = v),
          ),
        ),
        // TabBar fades its edges into surfaceOffset, the app bar color it is built for.
        Container(
          width: 420,
          color: PrimeTheme.of(context).colorScheme.surfaceOffset,
          child: TabBar(
            alignment: TabBarAlignment.center,
            labelStyle: PrimeTheme.of(context).textTheme.bodySmall,
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            items: const [
              Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.robotOutline), Text('Teach')]),
              Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.playCircleOutline), Text('Run')]),
              Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.history), Text('History')]),
            ],
          ),
        ),
      ],
    );
  }
}

class ListStates extends StatefulWidget {
  const ListStates({super.key});

  @override
  State<ListStates> createState() => _ListStatesState();
}

class _ListStatesState extends State<ListStates> {
  final List<String> _steps = ['Move to home', 'Open gripper', 'Move to pick', 'Close gripper'];
  int _selected = 1;

  @override
  Widget build(BuildContext context) {
    final colors = PrimeTheme.of(context).colorScheme;
    return SizedBox(
      width: 360,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < 2; i++)
            ListItem(
              dense: true,
              selected: i == _selected,
              accentColor: i == _selected ? colors.statusInfoDark : null,
              title: Text(_steps[i]),
              subtitle: Text('Step ${i + 1}'),
              onPressed: () => setState(() => _selected = i),
            ),
          const Divider(spacing: 8),
          SizedBox(
            height: 4 * 40,
            child: ReorderableList(
              itemCount: _steps.length,
              proxyDecorator: DragHandle.proxyDecorator,
              onReorderItem: (from, to) => setState(() => _steps.insert(to, _steps.removeAt(from))),
              itemBuilder: (context, i) => SizedBox(
                key: ValueKey(_steps[i]),
                height: 40,
                child: Row(
                  spacing: 8,
                  children: [
                    DragHandle(index: i),
                    Text(_steps[i], style: PrimeTheme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SurfaceStates extends StatelessWidget {
  const SurfaceStates({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        const SizedBox(width: 360, child: ProgressBar(value: 0.6, semanticLabel: 'Program progress')),
        const SizedBox(width: 360, child: ProgressBar()),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusPill(label: 'Running', variant: StatusPillVariant.info),
            StatusPill(label: 'pick-and-place.json', variant: StatusPillVariant.success, uppercase: false),
            Badge(icon: Icon(PrimeIcons.information), iconSize: 14, variant: BadgeVariant.info, child: Text('14PX ICON')),
          ],
        ),
        SizedBox(
          width: 360,
          child: Card(
            title: const Text('Joints'),
            trailing: const IconButton(icon: Icon(PrimeIcons.refresh), label: 'Refresh'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Label(label: const Text('Speed'), trailing: const Text('50%'), child: const ProgressBar(value: 0.5)),
                Input(dense: true, style: PrimeTheme.of(context).textTheme.mono, placeholder: '{"x": 0, "y": 0}'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class OverlayStates extends StatelessWidget {
  const OverlayStates({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        Button(label: const Text('Open dialog'), onPressed: () => showWideDialog(context)),
        Button(
          label: const Text('Show toast'),
          onPressed: () => Toast.show(context, message: 'Saved. A second toast replaces this one.'),
        ),
      ],
    );
  }
}

/// A 560px dialog whose primary action stays disabled until a name is typed.
Future<String?> showWideDialog(BuildContext context) {
  return Dialog.show<String>(
    context: context,
    title: const Text('Rename program'),
    semanticLabel: 'Rename program',
    width: 560,
    actions: const [
      DialogAction(label: Text('Cancel')),
      DialogAction(label: Text('Rename'), value: 'rename', variant: ButtonVariant.primary, disabled: true),
    ],
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text('Escape closes the dialog and Tab stays inside it. Rename stays disabled until the name is valid.'),
        Field(
          state: InputState.error,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Input(placeholder: 'Program name'),
              Hint(child: Text('Enter a name.')),
            ],
          ),
        ),
      ],
    ),
  );
}

class TypeScale extends StatelessWidget {
  const TypeScale({super.key});

  @override
  Widget build(BuildContext context) {
    final text = PrimeTheme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text('bodyDefault, 16px', style: text.bodyDefault),
        Text('bodySmall, 14px', style: text.bodySmall),
        Text('bodyCompact, 13px', style: text.bodyCompact),
        Text('bodyXSmall, 12px', style: text.bodyXSmall),
        Text('mono, 13px: {"joint_1": 12.5}', style: text.mono),
      ],
    );
  }
}
