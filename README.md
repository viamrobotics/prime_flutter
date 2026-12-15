# P.R.I.M.E. Flutter

**Pretty Rad Interactive Modular Elements**

Made with 💙 at Viam.

A collection of UI elements for Flutter, implementing Viam's design system.

> **Note**
> This is the Flutter implementation of Prime. For the web version, see [viamrobotics/prime](https://github.com/viamrobotics/prime).

## Features

Prime Flutter provides a set of polished, reusable widgets that adhere to a consistent design system:

-   **Avatar**: Circular avatars for user profiles or icons.
-   **Badge**: Status indicators with various semantic variants (success, danger, warning, info).
-   **Button**: Customizable buttons with multiple variants (primary, secondary, ghost, danger).
-   **Input**: Styled text fields with built-in focus states and icon support.
-   **ListItem**: Versatile list items with support for leading/trailing widgets and expansion.
-   **NavigationBar**: A custom bottom navigation bar.
-   **AppBar**: A clean, customizable app bar.
-   **PrimeSheet**: A modal bottom sheet with a modern look and feel.
-   **FilterPill**: Selectable chips for filtering content.
-   **Progress**, **ProgressBar**: A spinner, and a horizontal bar that fills to a value or sweeps.
-   **Scaffold**: A scaffold wrapper that integrates seamlessly with the Prime theme.
-   **PrimeBanner**, **SiteBanner**, **NotificationContainer** / **Notify**: Inline alerts, app-wide banners, and stacked notifications.
-   **IconButton**, **FloatingMenu**, **ContextMenu**, **NavDropdown**: Icon-only actions and anchored menus.
-   **Tooltip**, **Floating**: Hover/long-press hints and the anchored-popup primitive behind every menu.
-   **Pill**, **StatusPill**, **Kbd**, **InlineCode**, **CodeSnippet**: Compact tokens and read-only code.
-   **Markdown**: Renders GitHub-flavored Markdown, including text that is still streaming in.
-   **Label**, **NumericInput**, **SliderInput**, **RangeInput**, **VectorInput**, **Radio**: Form controls.
-   **SearchableSelect**, **Multiselect**, **RelativeTimePicker**: Searchable pickers and a relative/absolute time field.
-   **Breadcrumbs**, **NavigationBreadcrumb**, **Expandable**, **Takeover**: Navigation aids, disclosures, and full-screen flows.
-   **PrimeTable**, **DataGrid**: A simple table with row variants, and a sortable grid with a sticky header.
-   **Field**, **Hint**, **Checkbox**, **Textarea**, **DatePicker**, **StatusDot**: More form parts and indicators.
-   **Menu**, **Menubar**, **ContextMenuRegion**, **Popover**, **Collapsible**, **Modal**: Self-closing menus, popovers, disclosures, and modals.
-   **Panel**, **Folder**, **NumberField**, **PointField**, **SliderField**: Dense controls for tool panels.
-   **CodeEditor**: A code editor with syntax highlighting, a line-number gutter, and a diff view.
-   **Panes**, **SplitPane**: Resizable split-pane layouts driven by a layout tree, with tabbed stacks.
-   **TreeView**: An expandable, selectable tree with keyboard navigation.
-   **Chart**, **ChartPlot**, **ChartLegend**, **ChartTable**: A time-series line chart with a tooltip, a toggleable legend, and a table view.
-   **Card**, **DragHandle**, **Pressable**: A bordered surface, the grip for a reorderable list, and the hover, press and keyboard helper behind Prime's buttons.
-   **Scrollbar**: A thin scrollbar with Prime colors, hover and drag states, and an always-visible thumb.

### Web and desktop

The controls work with a keyboard and a screen reader: buttons, switches, segments, tabs and dropdowns take focus, show a focus ring when focused from the keyboard, and are pressed with Enter or Space; dialogs keep Tab inside, close on Escape and press their primary action on Enter. Tappable list items are buttons too, and toasts and notifications are announced and can be dismissed from the keyboard. For hold-to-run controls, `Button` and `Pressable` take `onPressStart` and `onPressEnd`. For dense layouts, use `ButtonSize.compact`, `IconButtonSize.compact`, `SegmentedButton.compact`, `Dialog.show(compact: true)`, `Toast.show(compact: true)`, `Dropdown.dense`, `Input.dense`, `ListItem.dense` and the `bodyCompact`, `bodyXSmall` and `mono` text styles.

The focus ring never covers a control's label or icon: a tab's ring is drawn around its content, outside its box, and `Pressable.focusRingOutset` does the same for a tappable widget of your own. `Scrollbar` is a thin Prime scrollbar with an always-visible thumb (`thumbVisibility`), a track (`trackVisibility`), hover and drag states, thumb dragging and track clicks; `PrimeApp` still adds a plain one to vertical scroll views on desktop, and skips it for a view wrapped in a `Scrollbar`.

Inside a `SelectionArea`, the labels of Prime's controls are not selectable. On the web with semantics enabled (for find-in-page), Flutter also puts the labels into the page as text, and the browser's own selection can pick them up on a drag. To stop that, call this once at startup. It adds one stylesheet, scoped to the semantics of Flutter views, and does nothing off the web:

```dart
void main() {
  SemanticsBinding.instance.ensureSemantics();
  PrimeWeb.disableNativeSelectionOfControlLabels();
  runApp(const MyApp());
}
```

## Getting started

Prime Flutter requires Flutter 3.50 or later.

Add `prime_flutter` to your `pubspec.yaml`:

```yaml
dependencies:
  prime_flutter:
    path: ./path/to/prime_flutter
```

## Usage

`PrimeApp` is the root of your app. It takes the place of `MaterialApp` or `CupertinoApp`, and is built on `package:flutter/widgets.dart` alone: Prime Flutter does not import Material or Cupertino, and an app built with it does not need to either.

```dart
import 'package:flutter/widgets.dart';
import 'package:prime_flutter/prime_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return PrimeApp(
      title: 'Prime Flutter Demo',
      theme: PrimeThemeData.light(),
      darkTheme: PrimeThemeData.dark(),
      home: const HomeScreen(),
    );
  }
}
```

With a declarative router, use `PrimeApp.router` and build pages with `PrimePage`, so they get Prime's page transitions:

```dart
final router = GoRouter(
  routes: [
    GoRoute(path: '/', pageBuilder: (context, state) => PrimePage(key: state.pageKey, child: const HomeScreen())),
  ],
);

PrimeApp.router(routerConfig: router);
```

### What the app root gives you

| You used to get it from Material | In Prime |
|---|---|
| `MaterialApp`, `MaterialApp.router` | `PrimeApp`, `PrimeApp.router` |
| `ThemeData`, `Theme.of` | `PrimeThemeData`, `PrimeTheme.of` / `PrimeTheme.maybeOf` |
| `MaterialPageRoute`, `MaterialPage` | `PrimePageRoute`, `PrimePage` |
| `PageTransitionsTheme` | `PrimeThemeData.pageTransitionsTheme` (`PrimePageTransitionsTheme`) |
| iOS back-swipe, Android predictive back | Built into the default page transitions |
| `Scaffold`, `AppBar` | `Scaffold`, `AppBar` |
| Material's `TextField` | `Input`, or `RawInput` for a field with chrome of your own |
| Selection handles and the copy/paste menu | `PrimeTextSelectionControls`, `PrimeTextSelectionToolbar` (the native menu on iOS) |
| `SelectionArea`, `SelectableText` | `SelectionArea` |
| `showModalBottomSheet` | `BottomSheet.show`, `PrimeModalSheetRoute` |
| `showDialog`, `AlertDialog` | `Dialog.show`, `Modal.show` |
| `ScaffoldMessenger`, `SnackBar` | `Toast.show`, `Notify.of` |
| `MaterialScrollBehavior` | `PrimeScrollBehavior` |
| Material's `Scrollbar`, `RawScrollbar` | `Scrollbar` |
| `Hero` animations | Work as usual: `PrimeApp` installs a `HeroController` |

### Localization

Prime takes its few built-in strings (Copy, Paste, and so on) from Flutter's `WidgetsLocalizations`, which is English and left-to-right by default. To follow the device language and text direction, add `flutter_localizations` to your app and pass its widgets delegate:

```dart
PrimeApp(
  localizationsDelegates: const [GlobalWidgetsLocalizations.delegate],
  supportedLocales: const [Locale('en'), Locale('ar')],
  // ...
);
```

### Still using some Material or Cupertino widgets?

They keep working under a `PrimeApp`. Widgets that look up `MaterialLocalizations` or `CupertinoLocalizations` (text fields, dialogs, pickers, and some third-party packages) need those delegates, which `PrimeApp` no longer adds for you. With the standalone `material_ui` package (Flutter 3.47 and later), one list covers Material, Cupertino and the widgets layer:

```dart
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

PrimeApp(
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  // ...
);
```

### Using Widgets

```dart
import 'package:prime_flutter/prime_flutter.dart';

// ...

Button(
  label: 'Click Me',
  variant: ButtonVariant.primary,
  onPressed: () {
    print('Button pressed!');
  },
)

Input(
  placeholder: 'Enter your name',
  leading: Icon(PrimeIcons.account),
)
```

## Theming

Prime Flutter uses `PrimeTheme` to manage colors, typography, and other design tokens. You can access the current theme using `PrimeTheme.of(context)`.

```dart
final theme = PrimeTheme.of(context);
final background = theme.colorScheme.surfaceBase;
final body = theme.textTheme.bodyDefault;
```

### Custom themes

Every color a Prime widget draws with is a field of `PrimeColorScheme`, so a scheme is a complete theme. `PrimeColorScheme.light()` and `PrimeColorScheme.dark()` are two of them. Start from one and change what you need with `copyWith`:

```dart
final scheme = PrimeColorScheme.light().copyWith(
  surfaceBase: const Color(0xFFFDF6E3),
  actionPrimaryBg: const Color(0xFF268BD2),
  actionPrimaryHover: const Color(0xFF1F78B8),
  chartSeries: const [Color(0xFF268BD2), Color(0xFFD33682)],
);

PrimeApp(
  theme: PrimeThemeData(colorScheme: scheme, textTheme: PrimeTextTheme.withColorScheme(scheme), cornerRadius: 8),
  home: const HomeScreen(),
)
```

The fields come in groups: surfaces, text, icons, actions, status (with their own text colors, since a status surface need not follow the page), an inverse surface and its text, charts, and `syntax` for code. States and quieter tones are derived from these: hover and press tint a background with `textPrimary`, and subtle text on an inverse surface is `textInverse` at lower opacity. Only the original fields are required by the constructor. The rest default to the light scheme's values.

### Typeface

Prime's text styles use [Public Sans](https://public-sans.digital.gov), which this package bundles in regular, medium, semibold and bold. You do not declare the font in your app. For a style of your own, name the bundled family:

```dart
const TextStyle(fontFamily: PrimeTypography.fontFamily, package: PrimeTypography.fontPackage, fontSize: 20);
```

Public Sans is licensed under the SIL Open Font License. The package's `NOTICES` file carries that license, and Flutter adds it to `LicenseRegistry` when it builds your app, so it shows on your licenses screen without any code.

## License

Copyright 2025 Viam Inc.
Apache 2.0
