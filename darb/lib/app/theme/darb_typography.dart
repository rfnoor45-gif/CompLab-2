import 'package:material_ui/material_ui.dart';

/// Three faces, each with one job:
///
/// * Kufam sets Arabic titles. It is a contemporary Kufic, the script that took
///   its name from the Iraqi city of Kufa.
/// * Vazirmatn sets all other Arabic, where reading comes first.
/// * Schibsted Grotesk sets Latin and every numeral, in titles and in text.
///
/// The engine picks per letter, so a street name or a number looks the same in
/// both languages. Three weights: 400 to read, 600 to find or act on, 700 for
/// titles.
abstract final class DarbTypography {
  static const String latin = 'SchibstedGrotesk';
  static const String arabicText = 'Vazirmatn';
  static const String arabicTitle = 'Kufam';

  static TextStyle _style({
    required double size,
    required FontWeight weight,
    required double leading,
    required Color color,
    String arabic = arabicText,
    double tracking = 0,
  }) => TextStyle(
    fontFamily: latin,
    fontFamilyFallback: [arabic],
    fontSize: size,
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
    height: leading,
    leadingDistribution: TextLeadingDistribution.even,
    letterSpacing: size * tracking,
    color: color,
  );

  /// The name beside the mark. Part of the logo, so it doesn't follow the
  /// person's text size or the theme's text styles.
  static TextStyle wordmark({required double size, required Color color}) =>
      _style(
        size: size,
        weight: FontWeight.w700,
        leading: 1,
        color: color,
        arabic: arabicTitle,
      );

  static TextTheme build({
    required String languageCode,
    required Color ink,
    required Color inkMuted,
  }) {
    final isArabic = languageCode == 'ar';

    // Arabic letters join, so tracking breaks words apart: it stays at zero.
    // Arabic also needs more leading for its ascenders and dots.
    TextStyle title(double size, FontWeight weight) => _style(
      size: size,
      weight: weight,
      leading: isArabic ? 1.4 : 1.2,
      color: ink,
      arabic: arabicTitle,
      tracking: isArabic ? 0 : -0.02,
    );
    TextStyle body(double size, FontWeight weight, Color color) => _style(
      size: size,
      weight: weight,
      leading: isArabic ? 1.6 : 1.45,
      color: color,
    );

    const regular = FontWeight.w400;
    const strong = FontWeight.w600;
    const heavy = FontWeight.w700;
    final page = title(32, heavy);
    final sheet = title(23, heavy);

    return TextTheme(
      // DARB has one display size. The larger Material slots share it, so that
      // no stock widget can bring in a bigger one.
      displayLarge: page,
      displayMedium: page,
      displaySmall: page,
      headlineLarge: page,
      headlineMedium: sheet,
      headlineSmall: sheet,
      titleLarge: title(20, strong),
      titleMedium: body(17, strong, ink),
      titleSmall: body(15, strong, ink),
      bodyLarge: body(16, regular, ink),
      bodyMedium: body(15, regular, inkMuted),
      bodySmall: body(13, regular, inkMuted),
      labelLarge: body(16, strong, ink),
      labelMedium: body(14, strong, inkMuted),
      labelSmall: body(12, strong, inkMuted),
    );
  }
}
