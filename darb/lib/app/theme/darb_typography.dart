import 'package:material_ui/material_ui.dart';

/// Alexandria for titles, IBM Plex Sans Arabic for everything read or tapped.
/// Both cover Arabic and Latin, so mixed text keeps one voice.
abstract final class DarbTypography {
  static const String display = 'Alexandria';
  static const String text = 'IBMPlexSansArabic';

  static TextTheme build({
    required String languageCode,
    required Color ink,
    required Color inkMuted,
  }) {
    final isArabic = languageCode == 'ar';

    // Arabic letters join, so tracking breaks words apart: it stays at zero.
    // Arabic also needs more leading for its ascenders and dots.
    TextStyle title(double size, FontWeight weight) => TextStyle(
      fontFamily: display,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      height: isArabic ? 1.45 : 1.15,
      letterSpacing: isArabic ? 0 : size * -0.02,
      color: ink,
    );

    TextStyle body(double size, FontWeight weight, Color color) => TextStyle(
      fontFamily: text,
      fontSize: size,
      fontWeight: weight,
      height: isArabic ? 1.6 : 1.45,
      letterSpacing: 0,
      color: color,
    );

    return TextTheme(
      displayLarge: title(56, FontWeight.w700),
      displayMedium: title(44, FontWeight.w700),
      displaySmall: title(36, FontWeight.w700),
      headlineLarge: title(32, FontWeight.w700),
      headlineMedium: title(26, FontWeight.w600),
      headlineSmall: title(22, FontWeight.w600),
      titleLarge: title(19, FontWeight.w600),
      titleMedium: body(17, FontWeight.w600, ink),
      titleSmall: body(15, FontWeight.w600, ink),
      bodyLarge: body(17, FontWeight.w400, ink),
      bodyMedium: body(15, FontWeight.w400, inkMuted),
      bodySmall: body(13, FontWeight.w400, inkMuted),
      labelLarge: body(16, FontWeight.w600, ink),
      labelMedium: body(13, FontWeight.w500, inkMuted),
      labelSmall: body(12, FontWeight.w500, inkMuted),
    );
  }
}
