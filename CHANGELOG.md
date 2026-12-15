## 0.3.8
Fills gaps found while building a Flutter web app on Prime: keyboard and screen-reader support on the core controls, compact sizes, and missing states. Everything is opt-in, and the default look is unchanged except where noted under "Behavior changes".

* Fixed the placeholder of `Input`, `Textarea` and other `RawInput` fields being clipped at the bottom inside a `Dialog` or any other `DefaultTextStyle` that sets a line height. The placeholder took the surrounding line height while the typed text did not, so it was taller than the field. The field's height is unchanged.
* Fixed `Floating` (behind `Tooltip`, menus, pickers and popovers) keeping its overlay shown while closed. On the web with semantics on, each closed instance left an empty, full-screen node over the page that took pointer and wheel events, so a platform view underneath (an `HtmlElementView`) received none. The overlay is now shown only while the popup is.
* Added `Pressable`, the hover and press helper behind Prime's buttons and menu items, to the public API. With `focusable` it takes keyboard focus, is pressed with Enter or Space, and draws a focus ring; it also takes `selected`, `focusNode`, `autofocus`, `focusRingRadius` and `mouseCursor`.
* `Button`, `IconButton`, `Switch`, `SegmentedButton` segments, `TabBar` tabs, the `Dropdown` trigger and a tappable `Card` take keyboard focus, show a focus ring when focused from the keyboard, are pressed with Enter or Space, and report their role and state (button, toggled, selected, expanded) to accessibility tools.
* `Button` gained `size` (`ButtonSize.compact` is 30px tall with 12px text, the size of Prime for the web's button), `loading` (a spinner in place of the icon, taps ignored), `selected`, `focusNode`, `autofocus` and `semanticLabel`. A label too long for its box now ends in an ellipsis instead of overflowing. `padding` defaults to `Button.defaultPadding`, or `Button.compactPadding` for the compact size.
* `IconButton` keeps its tooltip while disabled, and gained `focusNode` and `autofocus`.
* `Switch` gained `semanticLabel`, `focusNode` and `autofocus`.
* `SegmentedButton` gained `disabledSegments`. Segments shrink, with an ellipsis, when the row is too narrow.
* `TabBar` gained `alignment` (`TabBarAlignment.center`) and `labelStyle`. Icons in a tab follow its text color at 16px. The left and right arrow keys select the neighbouring tab.
* `Dropdown` follows an enclosing `Field`'s `state` and `disabled`, and gained `disabledItems`, `dense` (a 28px trigger, matching a dense `Input`), `focusNode` and `autofocus`. The list opens with Enter, Space or the down arrow; the arrows, Home and End move through the enabled items, Enter or Space picks one, Escape closes it, and focus returns to the trigger.
* `Dialog.show` gained `width`, `maxHeight` and `semanticLabel`, and `DialogAction` gained `disabled`. The dialog takes focus when it opens and keeps Tab inside itself, gives focus back when it closes, closes on Escape when the barrier or a close button could close it, presses its last enabled primary, danger or success action on Enter (outside text fields), and is announced as a dialog. `Dialog.close(context, result)` closes it from its content, for example from a form once it validates.
* `Toast.show` returns a `ToastHandle` (`dismiss()`, `isActive`) and gained `icon` and `replace`.
* `Button` and `Pressable` gained `onPressStart` and `onPressEnd`, for an action that runs only while held, such as jogging a robot. The press starts when a pointer goes down, or when Space or Enter goes down while focused, and ends when the pointer lifts or is cancelled, the key goes up, focus leaves, the control is disabled (or a `Button` set `loading`) or removed. Every start gets exactly one end, and the control shows its pressed state while held. With either callback set, Enter and Space call `onPressed` / `onTap` on key up instead of key down, the control claims taps even without `onPressed`, and a screen reader's single activation reports a start, an end and a tap.
* `Dialog.show` gained `compact` (a 14px title, 13px content, 30px buttons and 16px padding). `DialogAction` gained `loading` and `onPressed`, which runs instead of closing the dialog. New `DialogActions` draws a dialog's buttons from its content, so `disabled` and `loading` follow the content's state (a Save that is disabled until a form is valid), with the dialog's spacing and compact size, and Enter presses its default action.
* `Toast` gained `compact` (13px text, a 16px icon, 36px tall). Its close button takes keyboard focus, is in the page's Tab order, is pressed with Enter or Space, and is reported to screen readers as a "Dismiss notification" button. The toast is a live region, so screen readers announce it, and it stays up while focus is on it. The one-toast-at-a-time rule applies per `Overlay`, so toasts in separate Flutter views on one web page (multi-view embedding) no longer replace each other.
* `NotificationContainer` notifications pause their countdown while keyboard focus is on their dismiss button, and the dismiss buttons are in the Tab order of the page that sent them. A notification stays paused while hovered after a click on it (the countdown used to resume on pointer up).
* `IconButton` is a semantics node of its own, so a dismiss or delete button inside a banner, notification or list row is announced as its own button rather than merged into the surrounding text. It gained `IconButtonSize.compact` (30x30 with a 16px icon, matching a compact `Button`).
* `SegmentedButton` gained `compact` (30px tall, 12px text).
* `Card` gained `clipBehavior`, which clips the content inside the border so rows that paint their own hover or selected fill keep the rounded corners, and `compact` (a 13px title).
* `TabBar` gained `height` and `fadeColor`, for a bar on a white header, where the default grey fades showed as stripes. Each tab's label is now a semantics node of its own inside the tab, so on the web it is page text that the browser's find-in-page matches, instead of only the tab's `aria-label`. Screen readers still read the tab by that text.
* `ListItem` with `onPressed` takes keyboard focus, shows a focus ring when focused from the keyboard, is pressed with Enter or Space, and reports itself as a button. New `isolateTrailing` keeps a trailing control out of the item's tap area, hover and press highlight and button semantics.
* `DragHandle` keeps its tooltip while disabled, so a disabled handle can say why.
* Inside a `SelectionArea`, the labels of Prime's controls are no longer selectable text, and the control's own cursor (the pointer, or the forbidden cursor while disabled) shows over its label instead of the text cursor. A drag across a button, tab or segment selects nothing in it, and copied text leaves control labels out. This covers everything built on `Pressable` (`IconButton`, `TabBar` tabs, `SegmentedButton` segments, menu items, a tappable `Card`, dialog and toast close buttons) and `Button`, a tappable `ListItem`, the `Dropdown`, `MultiDropdown` and `NavDropdown` triggers and items, `Menu`, `FloatingMenu` and `Popover` triggers, `Checkbox`, `Radio`, `FilterPill`, `NavigationBar` items, `Expandable` and `ExpansionListItem` headers, `TreeView` rows, chart legend items, pane tabs, and a tappable `Avatar`, `Pill` value, `SiteBanner` link or `PrimeBanner` details toggle. Plain text, a `ListItem` without `onPressed` and text fields are unchanged. Find-in-page on the web still matches the labels.
* `Input` gained `onSubmit`, which receives the text (`onSubmitted` still works), and `style`, merged over the default text style, for example for monospace.
* `Label` gained `trailing`, a widget at the end of the label's line. `Divider` gained `spacing` and `indent`. `Badge` gained `iconSize`.
* `StatusPill` gained `StatusPillVariant.info` and `uppercase` (on by default).
* `ListItem` gained `selected`, `accentColor` (a bar along the leading edge) and `dense` (36px tall, 14px title).
* Added `ProgressBar`, a horizontal bar that fills to its `value`, or sweeps when the value is null.
* Added `Card`, a bordered surface with an optional title row and `onTap`.
* Added `DragHandle`, the grip for the widgets-layer `ReorderableList`, and `DragHandle.proxyDecorator`, which outlines the dragged item instead of shadowing it.
* Added `bodyCompact` (13px), `bodyXSmall` (12px) and `mono` (regular-weight Roboto Mono) to `PrimeTextTheme` and `PrimeTypography`. The text theme's fields are optional and derived from `bodySmall` when not given, so existing `PrimeTextTheme` constructors still compile.
* Added `borderMedium`, `statusWarningText` and `statusSuccessBright` to `PrimeColorScheme` (optional, defaulting to the light values), and `gray3`, `gray4`, `warningText` and `successBright` to `PrimeColors`. No widget uses them yet.
* The keyboard focus ring no longer covers a control's content. A `TabBar` tab's ring was drawn on the edge of the tab's content, so it cut through the icon and the last letter of the label; it is now drawn around the content with room to spare, outside the tab's box and clear of the selected underline, at any bar height. New `Pressable.focusRingOutset` does the same for a tappable widget of your own. The `Switch` ring sits outside the track instead of against the knob, the toast close button's ring surrounds the icon, and a `Button` whose custom `padding` leaves less than 4px beside the label draws its ring outside. Layout is unchanged, and the ring still shows only in keyboard mode.
* Added `Scrollbar`, a thin Prime scrollbar for a scroll view: 8px with Prime's thumb color on desktop, darker while hovered and while dragged, with its track shown on hover or with `trackVisibility`, and the theme's corner radius (at most half its width). `thumbVisibility` keeps the thumb visible whenever the content overflows. The thumb can be dragged and the track clicked on desktop and the desktop web. On Android and iOS it is 4px, shows only while scrolling unless `thumbVisibility` is set, and leaves touches to the content. `PrimeScrollBehavior` gives no second scrollbar to a scroll view directly under a `Scrollbar`.
* Added `PrimeWeb.disableNativeSelectionOfControlLabels()`. With semantics enabled on the web, Flutter puts every label into the page as text, so the browser's own selection picked up control labels on a drag or select-all even though Prime keeps them out of a `SelectionArea`. This installs one stylesheet that makes the text of semantics elements with a control role (button, tab, switch, checkbox, radio, menu item, option, link) unselectable, in every Flutter view on the page and nowhere else. It is installed once, takes a CSP `nonce`, and does nothing off the web. `PrimeWeb.controlLabelSelectionCss` is the rule, for a view inside a shadow root.
* The example app has a "Web and Desktop" screen.
* **BREAKING** for files that import both `package:flutter/material.dart` and `prime_flutter`: the new `Card` and `Scrollbar` share their names with Material's, like `Badge` and `Divider`.

### Behavior changes
* A disabled `Dropdown` now looks disabled, like a disabled `Input`: a gray fill and muted text. Before, it looked enabled.
* Only one toast shows at a time: `Toast.show` replaces the toast on screen. Pass `replace: false` to keep the old behavior, where toasts were drawn on top of each other in the same spot.
* Opening a `Dropdown` moves focus into its list, so it closes the on-screen keyboard of a focused text field.
* A tappable `ListItem` is a Tab stop and a button for screen readers. `Dialog` Enter handling moved from a shortcut to a key handler; it presses the same action as before.
* Control labels under a `SelectionArea` are no longer selected or copied with the page text (see above).
* Keyboard focus rings on `TabBar` tabs, `Switch` and the toast close button are drawn outside the control's box (see above), so they can reach a few pixels past it. Nothing changes until a control is focused from the keyboard.
* Semantics tree changes, with no visual change: every `IconButton` is its own node, and a `TabBar` tab's label is a child node of the tab. A test that reads a tab's selected state from the label's node should read it from the node's parent.
* A `switch` over `StatusPillVariant` with no default case must handle `info`, and one over `IconButtonSize` must handle `compact`.

## 0.3.7
* Fixed the bottom safe area under a `NavigationBar` (the iOS home indicator area) showing the scaffold background instead of the bar's color. `NavigationBar` now pads itself by the bottom inset, so its background reaches the screen edge while its items stay in place. `Scaffold` no longer wraps a `NavigationBar` in a `SafeArea`. Other bottom bars are still wrapped as before.

## 0.3.6
Every color a Prime widget draws with now comes from `PrimeColorScheme`, so a custom scheme restyles all of them. Before, several widgets used fixed colors or chose between two sets by checking whether the theme was dark.

* Added `PrimeColorScheme.copyWith`.
* Added scheme colors for what was fixed. They are optional and default to the light scheme's values, so existing custom schemes still compile:
  * Status: `statusDangerMedium`, `statusInfoMedium`, `statusSuccessMedium` and `statusWarningMedium` (borders), `statusWarningBright`, `statusPendingLight`, `statusPendingMedium` and `statusPendingDark`, and `statusTextPrimary` and `statusTextSecondary` for content on a status surface.
  * Actions: `actionPrimaryHover`, `actionPrimaryPressed` and `actionStatusFg` (text on a solid danger or success button).
  * Inverse: `surfaceInverse` and `textInverse`, used by the announcement `SiteBanner`, the dark `Pill` and the dark `Kbd`. Quieter tones on an inverse surface are `textInverse` at lower opacity.
  * Code: `syntax`, a `PrimeSyntaxColors`, used by `CodeEditor` and `CodeSnippet`. Left null, a light or dark set is chosen to suit `surfaceBase`, as before.
* `PrimeBanner`, `SiteBanner`, `Pill`, `StatusPill`, `Badge`, `StatusDot`, `Kbd`, `Input`, `Button`, `IconButton`, `Avatar` and `CodeEditor` read these in place of fixed colors.
* Hover and press on every button but the primary one now tint the background with `textPrimary` (10% and 20%) instead of with black. The light theme looks the same. In the dark theme they lighten instead of darkening a surface that was already dark.
* Fixed the primary `Button` and the dark `IconButton` in the dark theme turning near-black, under dark text, when hovered or pressed. `PrimeColorScheme.dark()` now gives them light hover and press colors.
* The danger `Button` takes its text color from `actionStatusFg`, like the success button, so it is white in the dark theme too.
* Small visual changes in the default themes, where a fixed color became a derived one: the unfilled part of a filled `PrimeBanner`'s progress bar, the outline-danger `Button` hover tint, the dismiss and expand icons on banners, and the quieter text, dismiss icon and dark `Pill` fill on inverse surfaces. Each moved by a shade at most.
* A test fails if a widget uses a fixed color again.

## 0.3.5
* Added `Markdown`, which renders GitHub-flavored Markdown with Prime's type and color: headings, emphasis, inline code, links (`onTapLink`), ordered, unordered and task lists, block quotes, rules, tables, and fenced code as a `CodeSnippet`. It accepts incomplete input, so text that is still streaming in can be rendered as it grows. `prime_flutter` now depends on the `markdown` package for parsing.

## 0.3.4
* Added `Chart`, a time-series line chart matching `prime-charts` in Prime for the web. `ChartSeries` and `ChartPoint` describe the lines, and a `null` value is a gap. `ChartPlot` draws the lines, grid, axes and a tooltip for the nearest point on hover, touch or arrow keys. `ChartLegend` shows or hides a series, and `ChartTable` lists the visible series by time. Bounds (`xMin`, `xMax`, `yMin`, `yMax`), `xFormat` and `yFormat`, `loading` and a custom `empty` state are supported. It is drawn with `CustomPainter` and adds no dependency.
* Added chart colors to `PrimeColorScheme`: `chartSeries` (the list a chart gives its series, in order), `chartGrid`, `chartAxis` and `chartAxisLabel`. They are optional and default to the light values, so existing custom schemes still compile, and a custom scheme can restyle charts by setting them. `PrimeColorScheme.dark()` sets its own. The values are in `PrimeColors` as `chartSeries`, `chartSeriesBright`, `chartAxis`, `chartAxisDim`, `chartAxisLabel` and `chartGridDim`.

## 0.3.3
* Added `automaticallyImplyLeading` to `AppBar`. Set it to false to hide the back button a poppable route would otherwise get, for screens that handle going back themselves. Defaults to true, so existing app bars are unchanged.
* `PrimeTheme` is now an `InheritedTheme`, and `Dialog.show`, `Modal.show`, `Takeover.show` and `Toast.show` carry the caller's `PrimeTheme` into what they open, as `BottomSheet.show` already tried to. A Prime flow inside an app that is not a `PrimeApp` can wrap itself in a `PrimeTheme`, and its dialogs and toasts no longer fail with "No PrimeTheme found in context". A screen-local theme (a dark panel, say) now reaches the dialogs it opens too.
* Fixed text typed into an `Input` being invisible in the dark theme: `PrimeColorScheme.dark()` set `inputText` to gray9, the color of the input's own fill. It is now gray0, like `textPrimary`.
* Added 9 icons to `PrimeIcons`, from Material Design Icons: `bluetooth`, `wifi`, `wifiStrength1` to `wifiStrength4`, `lockOpenOutline` (matches the existing outlined `lock`), `power` and `cellphoneWireless`.
* Added `tool/add_mdi_icons.py`, which adds Material Design Icons glyphs to `fonts/PrimeIcons.ttf` the way the existing ones were made, and prints the `PrimeIcons` constants for them.

## 0.3.2
* Fixed `PrimeIcons` glyphs drawing off-center. The font's horizontal metrics gave nearly every glyph a left side bearing of 0, so text renderers shifted each outline flush left inside its box, by up to 4px at 24px. The outlines are unchanged; the side bearings now match them. `test/icon_font_test.dart` checks every glyph.

## 0.3.1
* Prime now bundles the Public Sans typeface (regular, medium, semibold and bold) and uses it for every text style except `label`, which stays on Roboto Mono. Text in Prime widgets no longer falls back to the platform font, and an app does not need to add Public Sans to its own `pubspec.yaml`. `PrimeTypography.fontFamily` and `PrimeTypography.fontPackage` name the family for styles of your own.
* Added a `NOTICES` file carrying the SIL Open Font License for Public Sans. Flutter reads it at build time, so the font's license appears in `LicenseRegistry` and `showLicensePage`-style screens of any app that depends on `prime_flutter`, with no code in the app.

## 0.3.0
Brings the Flutter library up to the component set of Prime for the web (`prime-core`, plus `prime-ui`, `prime-controls`, `prime-editor`, `prime-panes` and `prime-tree`).

* Renamed components that only carried a prefix to avoid Material's names: `PrimeScaffold` to `Scaffold`, `PrimeAppBar` to `AppBar`, `PrimeDialog` and `PrimeDialogAction` to `Dialog` and `DialogAction`, `PrimeDropdown` and `PrimeMultiDropdown` to `Dropdown` and `MultiDropdown`, `SwitchToggle` to `Switch`, and `PanelTextField` to `TextField`. The old names still work but are deprecated. Run `dart fix --apply` to migrate. A file that also imports Material needs a `hide` or a prefix on one of the two imports.
* `PrimeApp` now fully replaces `MaterialApp` and `CupertinoApp` at the root of an app. The library imports `package:flutter/widgets.dart` only: nothing from Material, Cupertino, or `flutter_localizations`. A test fails if such an import comes back.
* **BREAKING** `PrimeApp` no longer adds `GlobalMaterialLocalizations`, `GlobalCupertinoLocalizations` or `GlobalWidgetsLocalizations`, and `prime_flutter` no longer depends on `flutter_localizations`. An app that still shows Material or Cupertino widgets under a `PrimeApp`, or that needs right-to-left or translated framework strings, passes the delegates it needs in `localizationsDelegates` (see the README).
* `PrimeApp` installs a `HeroController` (so `Hero`s fly), `PrimeScrollBehavior`, a `DefaultSelectionStyle` and an `IconTheme`, builds `home` and named `routes` with `PrimePageRoute`, and gained `onGenerateTitle`, `onNavigationNotification` and `scrollBehavior`. `shortcuts` now takes any `ShortcutActivator`.
* `PrimePageRoute` draws its own transitions: a slide with the iOS edge back-swipe on iOS, a slide on macOS, and a fade-through that follows Android's predictive back gesture elsewhere. Choose others per platform with `PrimeThemeData.pageTransitionsTheme` (`PrimePageTransitionsTheme`) or per route with `transitionsBuilder`; any `PageTransitionsBuilder` works. Added `PrimeSlidePageTransitionsBuilder` and `PrimeFadeThroughPageTransitionsBuilder`. `PrimePage` gained `fullscreenDialog`, `maintainState`, `canPop` and `onPopInvoked`.
* `Input` and `CodeEditor` are built on the new `RawInput` (an `EditableText` with selection gestures, handles, magnifier and copy/paste menu) instead of Material's `TextField`. They no longer need a `Material` ancestor. Added `PrimeTextSelectionControls`, `PrimeTextSelectionToolbar` (which shows the native menu on iOS), and `SelectionArea` for selectable static text.
* `BottomSheet.show` runs on the new `PrimeModalSheetRoute` instead of `showModalBottomSheet`, with drag-to-dismiss, and gained `isDismissible`, `enableDrag`, `useRootNavigator` and `routeSettings`. The sheet is outlined rather than shadowed, and so is the `Slider` thumb.
* `PrimeScaffold` gained `resizeToAvoidBottomInset` (on by default: the body now stays clear of the on-screen keyboard) and `floatingActionButton`, and sets the status bar icon brightness to suit its background.
* **BREAKING** Requires Flutter 3.50 or later. The repo pins its own Flutter version with FVM (`.fvmrc`); run `fvm flutter ...` when working on it.
* Added `PrimeTheme.maybeOf`, `PrimeThemeData.brightness` and `PrimeThemeData.copyWith`.
* The example app and the docs playground no longer import Material.
* **BREAKING** for files that import both `package:flutter/material.dart` and `prime_flutter`: the new `IconButton`, `Tooltip`, `Radio`, and `Checkbox` share names with Material widgets, so a file that uses the Material one now needs `import 'package:flutter/material.dart' hide IconButton, Tooltip, Radio, Checkbox;` (to switch to Prime's) or a `hide` on the `prime_flutter` import (to keep Material's). This follows the existing `Badge`/`Slider`/`Divider` convention.
* Aligned with the running `prime-core` demo site: `BadgeVariant.pending`, `progress`, and `inactive`; `ProgressVariant.dots`; a `language` on `CodeSnippet` for syntax highlighting; `CodeEditorLanguage.json5`; and `heading`, `buttonText`, `buttonIcon`, and `onButtonPressed` on `Multiselect`.
* Added `DateTimeInput` (time, date, or both), `tryFixJson` with `CodeEditor.fixJsonOnBlur`, Escape-to-close on every menu, popover, dropdown, calendar, `Modal` and `Takeover` (`Floating.onEscape`), and arrow-key navigation in `NavDropdown`.
* Added `CodeEditor`: syntax highlighting for Go, JavaScript, JSON, Python, SQL and TypeScript, a line-number gutter, line wrapping, read-only/disabled/invalid states, and a unified or split diff view (`original`, `diff`, `collapseUnchanged`) that stays editable, with deleted lines shown in place, including with `collapseUnchanged`.
* Added `Panes` and `SplitPane`: resizable split layouts driven by an immutable `LayoutNode` tree (`SplitNode`, `PaneNode`, `StackNode`), tabbed stacks, drag-to-rearrange (drag a tab or a `PaneDragTrigger` onto another pane's edge, middle, or tab strip), and the tree operations `setSplitRatio`, `movePane`, `swapPanes`, `stackPanes`, `moveStack`, `swapSlots`, `reorderPane`, `selectPane`, `removePane`, `updatePaneData`, `addPaneToUpperRight`, `findLayoutNode`, `listPanes`.
* `Panes` also supports keyboard move mode (`PaneMoveTrigger`: arrows, Tab, Enter, Escape, or tap to place) and floating windows (`FloatNode`, `FloatEntry`, `FloatRect`, with `floatPane`, `floatStack`, `setFloatRect`, `raiseFloat`, `removeFloat`, `floatEntryOf`). `PaneState` reports `isMoving`, `isFloating`, and `floatEntryId`. `Panes.floatBuilder` with `FloatWindowControls` replaces the default window chrome with your own.
* `CodeEditor` also has a search bar (Ctrl/Cmd+F: find, replace, replace all) and code folding from the gutter or with Ctrl/Cmd+Shift+[ and ].
* Added `Keybindings`, `Hotkey`, `Keybinding`, `KeybindingsRegistry`, and the formatters `formatKey`, `formatKeybinding`, `keybindingParts`.
* Added `TreeView`: expandable, selectable tree with single/multiple selection, `TreeBranchClick` modes, indent guides, and full keyboard navigation including type-ahead.
* `PrimeBanner` has two looks: `BannerAppearance.filled` (the `prime-core` banner, the default) and `BannerAppearance.outlined` (the current `prime-ui` banner).
* Added `PrimeBanner`, `SiteBanner`, and `NotificationContainer` with `Notify.of(context)` (info, warn, danger, success, pending).
* Added `IconButton`, `Tooltip`, `Floating`, `ContextMenu`, `ContextMenuItem`, `ContextMenuSeparator`, `FloatingMenu`, and `NavDropdown`.
* Added `Pill`, `StatusPill`, `Kbd`, `KbdGroup`, `InlineCode`, and `CodeSnippet`.
* Added `Label`, `NumericInput`, `SliderInput`, `RangeInput`, `VectorInput`, and `Radio`.
* Added `SearchableSelect`, `Multiselect`, and `RelativeTimePicker` (with `parseRelativeTime`, `parseDateValueString`, `formatDateValueString`).
* Added `Breadcrumbs`, `NavigationBreadcrumb` and its parts, `Expandable`, `Takeover` and its parts, and `PrimeTable`.
* Added `Field`, `Hint`, `Checkbox`, `Textarea`, and `StatusDot`. `Label`, `Input`, `Textarea`, `Checkbox` and `Hint` read `required`, `disabled` and `state` from an enclosing `Field`.
* Added `Menu` with `MenuItem`, `MenuCheckboxItem`, `MenuRadioGroup`, `MenuRadioItem`, `MenuGroup`, `MenuGroupHeading`, `MenuSub`, `MenuSeparator` and `MenuShortcut`; `Menubar`; `ContextMenuRegion`; `Popover`; and `Collapsible`.
* Added `DatePicker`, `Modal`, and `DataGrid` (sticky header, sortable columns, virtualized rows).
* Added `Combobox` (`ComboboxItem`) and `DateRangePicker` (`DateRange`), from the current web `prime-ui`. `SearchableSelect` gained `emptyText` and `onQueryChanged`.
* Added `AGGridTable` and `ColDef`, with the `columnDefs` / `rowData` / `height` shape of the web component. On the web it hosts the real AG Grid (when the `agGrid` global is present or `scriptUrl` is given) and passes `gridOptions` through; on iOS, Android, and desktop it is drawn natively by `DataGrid`.
* Tool-panel controls follow `prime-controls` 0.4.2: `PanelTextField` (now `TextField`), `hint` and `suffix` on `NumberField`, `SliderField` and `PointField`, `state` on `NumberField` and `PointField`, and per-axis `PointAxisOptions` plus `details` on `PointField`.
* Added tool-panel controls: `Panel`, `Folder`, `ControlRow`, `NumberField`, `PointField` (`PointValue`), and `SliderField`.
* Added 75 icons to `PrimeIcons` so the set matches Prime for the web (for example `calendarBlank`, `checkboxBlankOutline`, `folder`, `fileOutline`, `eyeOutline`, `contentPaste`, `menuRight`, `sparkles`). This includes the ML icons `imageClassification`, `objectDetection`, `onnx`, `pytorch`, and `tensorflow`.
* Added `minLines`, `maxLines`, and `dense` to `Input`, and `dense` to `NumericInput`.
* Fixed `PrimeDropdown` and `PrimeMultiDropdown` asserting in debug builds when disposed.
* Added `annotated`, `onText` and `offText` to `SwitchToggle`, `state` to `PrimeDropdown`, and `disabled` to `SegmentedButton`.
* Added `test/ts_parity_test.dart`: the TypeScript library's test suites translated to Flutter, one group per spec file.
* Example app: added `integration_test_web/ag_grid_test.dart`, which drives the real AG Grid in a browser (`flutter run -d chrome -t integration_test_web/ag_grid_test.dart`).
* Example app: added `integration_test/components_test.dart`, which drives the new showcase screens on a device or simulator (`flutter test integration_test -d <device>`).
* Added `disabled`, `readOnly`, `state` (`InputState`), `inputFormatters`, and `onTap` to `Input`. Defaults leave existing inputs unchanged.
* Added status mid-tone and accent primitives to `PrimeColors`: `dangerMedium`, `infoMedium`, `successMedium`, `warningMedium`, `warningBright`, `pendingLight`, `pendingMedium`, `pendingDark`.

## 0.2.25
* Added `padding` to `Button`, for dense layouts where several buttons share a row. Defaults to `Button.defaultPadding`, so existing buttons are unchanged.
* Added `childrenPadding` to `ExpansionListItem`, so expanded children can reclaim horizontal space. Defaults to `ExpansionListItem.defaultChildrenPadding`.

## 0.2.24
* Fixed `Button` press feedback being invisible on a quick tap. Press-and-hold is unchanged.

## 0.2.23
* Added `autofillHints` and `focusNode` to `Input`, so a form can participate in platform password autofill and chain focus between fields.
* Added `textInputAction` to `Input`, for setting the keyboard's action button (e.g. next, done, search).

## 0.2.19
* Add defaultTextStyle to Toast text so it avoids yellow udnerline

## 0.2.18
* Added `centerTitle` parameter to `PrimeAppBar`. Defaults to `true`. When `false`, leading + title + actions lay out in a `Row` with the title in `Expanded` for clean overflow, and the leading slot is no longer icon-width-constrained.
* Added `onPressed` callback to `Avatar`. When provided, the avatar becomes interactive — it darkens on hover (10% black scrim) and press (20% black scrim) and shows a click cursor on web/desktop.

## 0.2.17
* Added `ListItemGroup` widget.
* Added `surfaceHover` token to `PrimeColorScheme` for a light → medium → dark progression on hover/press states. **BREAKING** for code that constructs `PrimeColorScheme` directly — `surfaceHover` is now required.
* Reworked interactive color animation on `ListItem` and `Button`:
  * `ListItem` hover/press now step through `surfaceOffset` → `surfaceHover` → `surfaceHighlight` instead of jumping directly to the press color.
  * Fixed mid-tween dark flash on the standard `ListItem` variant (caused by interpolating from transparent black).
  * Primary `Button` now darkens through three phases (`gray9` → `gray9_5` → pure black) to match Prime web's primary action.
* Added grayscale primitives `gray1_5`, `gray7_5`, `gray9_5`, and `black` to `PrimeColors`.

## 0.2.16
* Allocate extra space for app bar.

## 0.2.15
* Add dialog
* Add switch

## 0.2.14
* Added `PrimeDropdown` widget for single-select from a list.
* Added `PrimeMultiDropdown` widget for multi-select from a list.

## 0.2.11
* Added `SegmentedButton` widget.

## 0.2.10

* Added `onChangedEnd` callback to `Slider` widget.

## 0.2.9

* Added `Slider` widget with custom colors, ranges, and divisions.

## 0.2.4
* added ghost button disabled state

## 0.2.0

* **BREAKING**: `Button`'s `label` parameter is now a `Widget?` instead of a `String`.
* **BREAKING**: `Badge`'s `child` parameter is now a `Widget?` instead of a `Widget`, and is optional.
* **BREAKING**: `ExpansionListItem`'s `title` parameter is now a `Widget?` instead of a `Widget`, and is optional.
* **BREAKING**: `BottomSheet`'s `show` method `title` parameter is now a `Widget?` instead of a `String?`.
* **BREAKING**: `NavigationBar`'s `NavigationBarItemData` `label` parameter is now a `Widget?` instead of a `String`.
* **BREAKING**: `TabBar`'s `items` parameter is now `List<Widget>` instead of `List<String>`.

## 0.0.1

* TODO: Describe initial release.
