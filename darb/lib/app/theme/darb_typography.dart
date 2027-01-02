import 'package:material_ui/material_ui.dart';

/// Vazirmatn sets Arabic, Figtree sets Latin and all numerals. The engine picks
/// per letter, so mixed text looks the same in both languages.
///
/// Three weights: 400 to read, 600 to act on or find, 700 for titles.
abstract final class DarbTypography {
  static const String latin = 'Figtree';
  static const String arabic = 'Vazirmatn';

  static TextTheme build({
    required String languageCode,
    required Color ink,
    required Color inkMuted,
  }) {
    final isArabic = languageCode == 'ar';

    // Arabic letters join, so tracking breaks words apart: it stays at zero.
    // Arabic also needs more leading for its ascenders and dots.
    TextStyle style(
      double size,
      FontWeight weight,
      Color color, {
      double leading = 1.4,
      double tracking = 0,
    }) => TextStyle(
      fontFamily: latin,
      fontFamilyFallback: const [arabic],
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      height: isArabic ? leading + 0.15 : leading,
      leadingDistribution: TextLeadingDistribution.even,
      letterSpacing: isArabic ? 0 : size * tracking,
      color: color,
    );

    const regular = FontWeight.w400;
    const strong = FontWeight.w600;
    const title = FontWeight.w700;

    final page = style(30, title, ink, leading: 1.2, tracking: -0.02);
    final sheet = style(22, title, ink, leading: 1.25, tracking: -0.015);
    final section = style(18, strong, ink, leading: 1.3, tracking: -0.01);

    return TextTheme(
      // DARB has one display size. The larger Material slots share it, so that
      // no stock widget can bring in a bigger one.
      displayLarge: page,
      displayMedium: page,
      displaySmall: page,
      headlineLarge: page,
      headlineMedium: sheet,
      headlineSmall: sheet,
      titleLarge: section,
      titleMedium: style(16, strong, ink),
      titleSmall: style(15, strong, ink),
      bodyLarge: style(16, regular, ink, leading: 1.45),
      bodyMedium: style(14, regular, inkMuted, leading: 1.45),
      bodySmall: style(13, regular, inkMuted, leading: 1.45),
      labelLarge: style(16, strong, ink, leading: 1.25),
      labelMedium: style(13, strong, inkMuted),
      labelSmall: style(12, strong, inkMuted),
    );
  }
}
