import 'package:flutter/widgets.dart';

import 'prime_color_scheme.dart';
import 'prime_typography.dart';

class PrimeTextTheme {
  final TextStyle heading;
  final TextStyle title;
  final TextStyle bodyDefault;
  final TextStyle bodySmall;
  final TextStyle label;
  final TextStyle link;

  final TextStyle? _bodyCompact;
  final TextStyle? _bodyXSmall;
  final TextStyle? _mono;

  /// 13px body text for dense desktop and web layouts. Defaults to [bodySmall] at 13px.
  TextStyle get bodyCompact => _bodyCompact ?? bodySmall.merge(PrimeTypography.bodyCompact.copyWith(color: bodySmall.color));

  /// 12px body text: captions, table cells and toolbar labels. Defaults to [bodySmall] at 12px.
  TextStyle get bodyXSmall => _bodyXSmall ?? bodySmall.merge(PrimeTypography.bodyXSmall.copyWith(color: bodySmall.color));

  /// Regular-weight monospace body text, for values and code. Defaults to
  /// [PrimeTypography.mono] in [bodySmall]'s color.
  TextStyle get mono => _mono ?? PrimeTypography.mono.copyWith(color: bodySmall.color);

  const PrimeTextTheme({
    required this.heading,
    required this.title,
    required this.bodyDefault,
    required this.bodySmall,
    required this.label,
    required this.link,
    TextStyle? bodyCompact,
    TextStyle? bodyXSmall,
    TextStyle? mono,
  }) : _bodyCompact = bodyCompact,
       _bodyXSmall = bodyXSmall,
       _mono = mono;

  factory PrimeTextTheme.base() {
    return const PrimeTextTheme(
      heading: PrimeTypography.heading,
      title: PrimeTypography.title,
      bodyDefault: PrimeTypography.bodyDefault,
      bodySmall: PrimeTypography.bodySmall,
      label: PrimeTypography.label,
      link: PrimeTypography.link,
    );
  }

  factory PrimeTextTheme.withColorScheme(PrimeColorScheme c) {
    return PrimeTextTheme(
      heading: PrimeTypography.heading.copyWith(color: c.textPrimary),
      title: PrimeTypography.title.copyWith(color: c.textPrimary),
      bodyDefault: PrimeTypography.bodyDefault.copyWith(color: c.textPrimary),
      bodySmall: PrimeTypography.bodySmall.copyWith(color: c.textPrimary),
      label: PrimeTypography.label.copyWith(color: c.textTertiary),
      link: PrimeTypography.link.copyWith(color: c.inputFocus),
    );
  }
}
