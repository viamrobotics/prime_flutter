import 'package:flutter/foundation.dart' show kIsWeb;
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
        ShowcaseSection(
          title: 'Press and hold',
          description: 'Buttons that act only while held, with the pointer or with Space or Enter.',
          child: HoldStates(),
        ),
        ShowcaseSection(
          title: 'Compact controls',
          description: 'Compact IconButton, SegmentedButton and Card title.',
          child: CompactStates(),
        ),
        ShowcaseSection(
          title: 'Card clipping',
          description: 'Rows that paint their own fill stay inside the corners with clipBehavior.',
          child: CardClipStates(),
        ),
        ShowcaseSection(
          title: 'Tabs on a white header',
          description: 'height and fadeColor match the bar to the surface it sits on.',
          child: WhiteHeaderTabs(),
        ),
        ShowcaseSection(
          title: 'List item with its own control',
          description: 'isolateTrailing keeps the trailing controls out of the row\'s tap, hover and button semantics.',
          child: IsolatedTrailingList(),
        ),
        ShowcaseSection(title: 'Type scale', description: 'The compact sizes and the monospace body style.', child: TypeScale()),
        ShowcaseSection(
          title: 'Controls in selectable text',
          description:
              'Inside a SelectionArea the text is selectable, but control labels are not, and show the pointer. '
              'On the web with semantics on, PrimeWeb.disableNativeSelectionOfControlLabels() also keeps them out of the browser\'s selection.',
          child: SelectableControls(),
        ),
        ShowcaseSection(
          title: 'Focus rings',
          description: 'Press Tab to reach the tabs. The ring wraps each tab\'s icon and label without touching them, at both bar sizes.',
          child: FocusRingStates(),
        ),
        ShowcaseSection(
          title: 'Scrollbar',
          description:
              'A thumb that stays visible while the list overflows, a visible track, and a horizontal scrollbar. Hover or drag the thumb.',
          child: ScrollbarStates(),
        ),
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
        Button(label: const Text('Open compact dialog'), onPressed: () => showCompactDialog(context)),
        Button(
          label: const Text('Show compact toast'),
          onPressed: () => Toast.show(context, message: 'Renamed to Pick and place.', variant: ToastVariant.success, compact: true),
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

/// A compact dialog whose Rename action follows the form: disabled while the
/// name is empty, loading while it saves, and closing the dialog when done.
Future<String?> showCompactDialog(BuildContext context) {
  return Dialog.show<String>(
    context: context,
    title: const Text('Rename program'),
    semanticLabel: 'Rename program',
    compact: true,
    showCloseButton: false,
    child: const CompactRenameForm(),
  );
}

class CompactRenameForm extends StatefulWidget {
  const CompactRenameForm({super.key, this.initialName = ''});

  final String initialName;

  @override
  State<CompactRenameForm> createState() => _CompactRenameFormState();
}

class _CompactRenameFormState extends State<CompactRenameForm> {
  late final TextEditingController _name = TextEditingController(text: widget.initialName);
  bool _saving = false;

  bool get _valid => _name.text.trim().isNotEmpty;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (mounted) Dialog.close(context, _name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        const Text('Rename stays disabled until the name is filled in.'),
        Field(
          state: _valid ? InputState.none : InputState.error,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Input(controller: _name, dense: true, autofocus: true, placeholder: 'Program name', onChanged: (_) => setState(() {})),
              if (!_valid) const Hint(child: Text('Enter a name.')),
            ],
          ),
        ),
        DialogActions<String>(
          actions: [
            const DialogAction(label: Text('Cancel')),
            DialogAction(
              label: const Text('Rename'),
              variant: ButtonVariant.primary,
              disabled: !_valid,
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ],
    );
  }
}

class HoldStates extends StatefulWidget {
  const HoldStates({super.key});

  @override
  State<HoldStates> createState() => _HoldStatesState();
}

class _HoldStatesState extends State<HoldStates> {
  String? _jogging;

  void _start(String axis) => setState(() => _jogging = axis);

  void _end() => setState(() => _jogging = null);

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
            for (final axis in ['+X', '-X'])
              Button(
                label: Text('Jog $axis'),
                size: ButtonSize.compact,
                icon: Icon(axis.startsWith('+') ? PrimeIcons.plus : PrimeIcons.minus),
                onPressStart: () => _start(axis),
                onPressEnd: _end,
              ),
            Button(
              label: const Text('Jog +Z'),
              size: ButtonSize.compact,
              icon: const Icon(PrimeIcons.plus),
              disabled: true,
              onPressStart: () => _start('+Z'),
              onPressEnd: _end,
            ),
            Button(
              label: const Text('Hold to run'),
              variant: ButtonVariant.primary,
              onPressStart: () => _start('program'),
              onPressEnd: _end,
            ),
          ],
        ),
        Text(_jogging == null ? 'Idle' : 'Jogging $_jogging while held', style: PrimeTheme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class CompactStates extends StatefulWidget {
  const CompactStates({super.key});

  @override
  State<CompactStates> createState() => _CompactStatesState();
}

class _CompactStatesState extends State<CompactStates> {
  Set<String> _space = {'joint'};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Row(
          spacing: 8,
          children: [
            Button(label: const Text('Compact'), size: ButtonSize.compact, onPressed: () {}),
            IconButton(
              icon: const Icon(PrimeIcons.refresh),
              label: 'Refresh',
              size: IconButtonSize.compact,
              variant: IconButtonVariant.secondary,
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(PrimeIcons.pencilOutline),
              label: 'Rename',
              size: IconButtonSize.compact,
              variant: IconButtonVariant.ghost,
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(PrimeIcons.trashCanOutline),
              label: 'Delete',
              size: IconButtonSize.compact,
              variant: IconButtonVariant.danger,
              onPressed: () {},
            ),
            SegmentedButton<String>(
              compact: true,
              segments: const {'joint': Text('Joint'), 'cartesian': Text('Cartesian')},
              selected: _space,
              onSelectionChanged: (v) => setState(() => _space = v),
            ),
          ],
        ),
        SizedBox(
          width: 300,
          child: Card(
            compact: true,
            padding: const EdgeInsets.all(12),
            title: const Text('Joints'),
            trailing: IconButton(icon: const Icon(PrimeIcons.refresh), label: 'Refresh', size: IconButtonSize.compact, onPressed: () {}),
            child: Text('A compact card title is 13px.', style: PrimeTheme.of(context).textTheme.bodyCompact),
          ),
        ),
      ],
    );
  }
}

class CardClipStates extends StatelessWidget {
  const CardClipStates({super.key, this.only});

  /// Shows one of the two cards, for screenshots.
  final Clip? only;

  @override
  Widget build(BuildContext context) {
    final colors = PrimeTheme.of(context).colorScheme;
    Widget card(Clip clip) => SizedBox(
      width: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Text(
            clip == Clip.none ? 'clipBehavior: Clip.none' : 'clipBehavior: Clip.antiAlias',
            style: PrimeTheme.of(context).textTheme.mono,
          ),
          Card(
            padding: EdgeInsets.zero,
            clipBehavior: clip,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListItem(
                  dense: true,
                  selected: true,
                  accentColor: colors.statusInfoDark,
                  title: const Text('Move to home'),
                  onPressed: () {},
                ),
                ListItem(dense: true, title: const Text('Open gripper'), onPressed: () {}),
                ListItem(dense: true, selected: true, title: const Text('Move to pick'), onPressed: () {}),
              ],
            ),
          ),
        ],
      ),
    );
    if (only != null) return card(only!);
    return Wrap(spacing: 16, runSpacing: 16, children: [card(Clip.none), card(Clip.antiAlias)]);
  }
}

class WhiteHeaderTabs extends StatefulWidget {
  const WhiteHeaderTabs({super.key, this.configured = true});

  /// Uses the `height` and `fadeColor` options. False shows the defaults.
  final bool configured;

  @override
  State<WhiteHeaderTabs> createState() => _WhiteHeaderTabsState();
}

class _WhiteHeaderTabsState extends State<WhiteHeaderTabs> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final theme = PrimeTheme.of(context);
    return Container(
      width: 420,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceBase,
        border: Border(bottom: BorderSide(color: theme.colorScheme.borderSubtle)),
      ),
      child: TabBar(
        alignment: TabBarAlignment.center,
        labelStyle: theme.textTheme.bodyCompact.copyWith(fontWeight: FontWeight.w500),
        height: widget.configured ? 36 : 44,
        fadeColor: widget.configured ? theme.colorScheme.surfaceBase : null,
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        items: const [
          Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.cursorMove), Text('Teach')]),
          Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.formatListBulleted), Text('Program')]),
          Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.playCircleOutline), Text('Run')]),
        ],
      ),
    );
  }
}

class IsolatedTrailingList extends StatefulWidget {
  const IsolatedTrailingList({super.key});

  @override
  State<IsolatedTrailingList> createState() => _IsolatedTrailingListState();
}

class _IsolatedTrailingListState extends State<IsolatedTrailingList> {
  int _selected = 0;
  String _status = 'Tap a row to select it, or hold Go to to move there.';

  @override
  Widget build(BuildContext context) {
    final colors = PrimeTheme.of(context).colorScheme;
    const points = ['Home', 'Above bin', 'Pick'];
    return SizedBox(
      width: 380,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Card(
            padding: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < points.length; i++)
                  ListItem(
                    dense: true,
                    selected: i == _selected,
                    accentColor: i == _selected ? colors.statusInfoDark : null,
                    title: Text(points[i]),
                    onPressed: () => setState(() {
                      _selected = i;
                      _status = 'Selected ${points[i]}';
                    }),
                    isolateTrailing: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        Button(
                          label: const Text('Go to'),
                          size: ButtonSize.compact,
                          onPressStart: () => setState(() => _status = 'Moving to ${points[i]} while held'),
                          onPressEnd: () => setState(() => _status = 'Stopped'),
                        ),
                        IconButton(
                          icon: const Icon(PrimeIcons.trashCanOutline),
                          label: 'Delete ${points[i]}',
                          size: IconButtonSize.compact,
                          variant: IconButtonVariant.danger,
                          onPressed: () => setState(() => _status = 'Delete ${points[i]}'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Text(_status, style: PrimeTheme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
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

class SelectableControls extends StatefulWidget {
  const SelectableControls({super.key});

  @override
  State<SelectableControls> createState() => _SelectableControlsState();
}

class _SelectableControlsState extends State<SelectableControls> {
  int _tab = 0;
  Set<String> _mode = {'step'};
  int _row = 0;
  bool _nativeSelectionOff = false;

  @override
  Widget build(BuildContext context) {
    final theme = PrimeTheme.of(context);
    return SelectionArea(
      child: Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: 420,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              const Text('Pick and place, saved 2 minutes ago. Select this text to copy it.'),
              Container(
                color: theme.colorScheme.surfaceOffset,
                child: TabBar(
                  selectedIndex: _tab,
                  onDestinationSelected: (i) => setState(() => _tab = i),
                  items: const [
                    Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.codeBraces), Text('Program')]),
                    Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.robotOutline), Text('Teach')]),
                    Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.playCircleOutline), Text('Run')]),
                  ],
                ),
              ),
              Row(
                spacing: 8,
                children: [
                  Button(label: const Text('Save program'), variant: ButtonVariant.primary, onPressed: () {}),
                  const Button(label: Text('Discard'), disabled: true),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: SegmentedButton<String>(
                  segments: const {'step': Text('Step'), 'continuous': Text('Continuous')},
                  selected: _mode,
                  onSelectionChanged: (v) => setState(() => _mode = v),
                ),
              ),
              for (final (i, name) in ['Move to home', 'Open gripper'].indexed)
                ListItem(dense: true, selected: i == _row, title: Text(name), onPressed: () => setState(() => _row = i)),
              const ListItem(dense: true, title: Text('Read-only row'), subtitle: Text('No onPressed, so its text selects')),
              const Text('Robot arm xArm6 on part main. Joint limits apply.'),
              Row(
                spacing: 12,
                children: [
                  Button(
                    label: const Text('Keep labels out of browser selection'),
                    size: ButtonSize.compact,
                    disabled: !kIsWeb || _nativeSelectionOff,
                    onPressed: () => setState(() => _nativeSelectionOff = PrimeWeb.disableNativeSelectionOfControlLabels()),
                  ),
                  Flexible(
                    child: Text(
                      !kIsWeb
                          ? 'Web only.'
                          : _nativeSelectionOff
                          ? 'On: a drag no longer selects control labels.'
                          : 'Off: with semantics on, a drag selects labels.',
                      style: theme.textTheme.bodyXSmall.copyWith(color: theme.colorScheme.textSecondary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FocusRingStates extends StatefulWidget {
  const FocusRingStates({super.key});

  @override
  State<FocusRingStates> createState() => _FocusRingStatesState();
}

class _FocusRingStatesState extends State<FocusRingStates> {
  int _tab = 0;
  int _compactTab = 1;
  bool _on = true;

  static const _items = [
    Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.robotOutline), Text('Teach')]),
    Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.codeBraces), Text('Program')]),
    Row(mainAxisSize: MainAxisSize.min, spacing: 6, children: [Icon(PrimeIcons.playCircleOutline), Text('Run')]),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = PrimeTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Container(
          width: 420,
          color: theme.colorScheme.surfaceOffset,
          child: TabBar(selectedIndex: _tab, onDestinationSelected: (i) => setState(() => _tab = i), items: _items),
        ),
        Container(
          width: 420,
          color: theme.colorScheme.surfaceBase,
          child: TabBar(
            height: 36,
            alignment: TabBarAlignment.center,
            fadeColor: theme.colorScheme.surfaceBase,
            labelStyle: theme.textTheme.bodyCompact.copyWith(fontWeight: FontWeight.w500),
            selectedIndex: _compactTab,
            onDestinationSelected: (i) => setState(() => _compactTab = i),
            items: _items,
          ),
        ),
        Row(
          spacing: 12,
          children: [
            Button(label: const Text('Run'), size: ButtonSize.compact, onPressed: () {}),
            IconButton(icon: const Icon(PrimeIcons.playCircleOutline), label: 'Run', size: IconButtonSize.compact, onPressed: () {}),
            Switch(value: _on, semanticLabel: 'Freedrive', onChanged: (value) => setState(() => _on = value)),
          ],
        ),
      ],
    );
  }
}

class ScrollbarStates extends StatefulWidget {
  const ScrollbarStates({super.key});

  @override
  State<ScrollbarStates> createState() => _ScrollbarStatesState();
}

class _ScrollbarStatesState extends State<ScrollbarStates> {
  final _steps = ScrollController();
  final _log = ScrollController();
  final _joints = ScrollController();

  @override
  void dispose() {
    _steps.dispose();
    _log.dispose();
    _joints.dispose();
    super.dispose();
  }

  Widget _box(BuildContext context, Widget child, {double width = 200, double height = 160}) {
    final colors = PrimeTheme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.surfaceBase,
        border: Border.all(color: colors.borderSubtle),
        borderRadius: BorderRadius.circular(PrimeTheme.of(context).cornerRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = PrimeTheme.of(context).textTheme;
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text('thumbVisibility', style: text.bodyXSmall),
            _box(
              context,
              Scrollbar(
                controller: _steps,
                thumbVisibility: true,
                child: ListView.builder(
                  controller: _steps,
                  itemCount: 20,
                  itemBuilder: (context, i) => ListItem(dense: true, title: Text('Step ${i + 1}')),
                ),
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text('thumbVisibility + trackVisibility', style: text.bodyXSmall),
            _box(
              context,
              Scrollbar(
                controller: _log,
                thumbVisibility: true,
                trackVisibility: true,
                child: ListView.builder(
                  controller: _log,
                  padding: const EdgeInsets.all(8),
                  itemCount: 40,
                  itemBuilder: (context, i) => Text('12:00:${i.toString().padLeft(2, '0')} joint_$i ok', style: text.mono),
                ),
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text('Horizontal', style: text.bodyXSmall),
            _box(
              context,
              Scrollbar(
                controller: _joints,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _joints,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
                  child: Row(
                    spacing: 8,
                    children: [for (var i = 1; i <= 8; i++) Badge(variant: BadgeVariant.info, child: Text('J$i 12.5°'))],
                  ),
                ),
              ),
              width: 416,
              height: 56,
            ),
          ],
        ),
      ],
    );
  }
}
