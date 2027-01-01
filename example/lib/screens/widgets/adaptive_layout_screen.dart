import 'package:flutter/widgets.dart';
import 'package:prime_flutter/prime_flutter.dart';

/// Resize the window, or rotate a tablet, to see each layout.
class AdaptiveLayoutScreen extends StatefulWidget {
  const AdaptiveLayoutScreen({super.key});

  @override
  State<AdaptiveLayoutScreen> createState() => _AdaptiveLayoutScreenState();
}

class _AdaptiveLayoutScreenState extends State<AdaptiveLayoutScreen> {
  static const _resources = ['arm-1', 'base-1', 'camera-1', 'gripper-1', 'motor-1'];

  int _selectedIndex = 0;
  String? _resource;

  @override
  Widget build(BuildContext context) {
    final resource = _resource;
    return AdaptiveScaffold(
      appBar: AppBar(title: Text('Adaptive Layout: ${WindowSizeClass.of(context).name}')),
      railLeading: const Icon(PrimeIcons.viamFlutter),
      railTrailing: const Avatar(child: Text('VP')),
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      items: const [
        NavigationBarItemData(icon: PrimeIcons.robotOutline, label: Text('Resources')),
        NavigationBarItemData(icon: PrimeIcons.pencilOutline, label: Text('Form')),
      ],
      body: _selectedIndex == 0
          ? ListDetailScaffold(
              list: ListView(
                children: [for (final name in _resources) ListItem(title: Text(name), onPressed: () => setState(() => _resource = name))],
              ),
              detail: resource == null
                  ? null
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 16,
                      children: [
                        Text(resource, style: PrimeTheme.of(context).textTheme.heading),
                        Button(
                          label: const Text('Close'),
                          variant: ButtonVariant.secondary,
                          onPressed: () => setState(() => _resource = null),
                        ),
                      ],
                    ),
              emptyDetail: const Center(child: Text('Select a resource')),
            )
          : const SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: MaxWidthBox(
                child: Column(
                  spacing: 16,
                  children: [
                    Input(placeholder: 'Name'),
                    Input(placeholder: 'Description'),
                  ],
                ),
              ),
            ),
    );
  }
}
