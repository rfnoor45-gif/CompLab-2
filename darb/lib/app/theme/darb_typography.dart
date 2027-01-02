import 'package:material_ui/material_ui.dart';

/// One family in two weights. Hierarchy comes from size and position.
///
/// IBM Plex Sans Arabic is a grotesque drawn for Arabic and Latin together, so
/// mixed text keeps one voice. Its condensed cut is used for numerals only, in
/// `DarbFolio`.
abstract final class DarbTypography {
  static const String family = 'IBMPlexSansArabic';
  static const String numerals = 'IBMPlexSansCondensed';

  static TextTheme build({
    required String languageCode,
    required Color ink,
    required Color inkMuted,
  }) {
    final isArabic = languageCode == 'ar';

    // Arabic letters join, so tracking breaks words apart: it stays at zero.
    // Arabic also needs more leading for its ascenders and dots.
    TextStyle title(double size) => TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: isArabic ? 1.4 : 1.1,
      letterSpacing: isArabic ? 0 : size * -0.03,
      color: ink,
    );

    TextStyle body(double size, FontWeight weight, Color color) => TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      height: isArabic ? 1.6 : 1.45,
      letterSpacing: 0,
      color: color,
    );

    return TextTheme(
      displayLarge: title(72),
      displayMedium: title(60),
      displaySmall: title(52),
      headlineLarge: title(36),
      headlineMedium: title(28),
      headlineSmall: title(24),
      titleLarge: title(20),
      titleMedium: body(17, FontWeight.w700, ink),
      titleSmall: body(15, FontWeight.w700, ink),
      bodyLarge: body(17, FontWeight.w400, ink),
      bodyMedium: body(15, FontWeight.w400, inkMuted),
      bodySmall: body(13, FontWeight.w400, inkMuted),
      labelLarge: body(17, FontWeight.w700, ink),
      labelMedium: body(13, FontWeight.w400, inkMuted),
      labelSmall: body(12, FontWeight.w400, inkMuted),
    );
  }
}
