import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'darb_colors.dart';
import 'darb_tokens.dart';
import 'darb_typography.dart';

abstract final class DarbTheme {
  /// Typography depends on the script, so a theme belongs to one language.
  static ThemeData build({
    required Brightness brightness,
    required String languageCode,
  }) {
    final isDark = brightness == Brightness.dark;
    final c = isDark ? DarbColors.dark : DarbColors.light;
    final text = DarbTypography.build(
      languageCode: languageCode,
      ink: c.ink,
      inkMuted: c.inkMuted,
    );

    // Material widgets that DARB does not restyle (the licence page, text
    // selection, dialogs) still pick up the right colours from here.
    final scheme =
        ColorScheme.fromSeed(
          seedColor: c.accent,
          brightness: brightness,
        ).copyWith(
          primary: c.accent,
          onPrimary: c.onAccent,
          secondary: c.ink,
          onSecondary: c.background,
          error: c.accentInk,
          surface: c.surface,
          onSurface: c.ink,
          onSurfaceVariant: c.inkMuted,
          surfaceContainerLowest: c.background,
          surfaceContainerLow: c.surface,
          surfaceContainer: c.surface,
          surfaceContainerHigh: c.surfaceRaised,
          surfaceContainerHighest: c.surfaceRaised,
          outline: c.outline,
          outlineVariant: c.line,
          surfaceTint: Colors.transparent,
          scrim: c.scrim,
        );

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      extensions: [c],
      fontFamily: DarbTypography.text,
      textTheme: text,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      // Touch targets keep their size on every platform.
      visualDensity: VisualDensity.standard,
      // Flat press feedback: no ripple shaders on mid-range GPUs.
      splashFactory: NoSplash.splashFactory,
      highlightColor: c.ink.withValues(alpha: 0.08),
      hoverColor: c.ink.withValues(alpha: 0.04),
      focusColor: c.ink.withValues(alpha: 0.12),
      dividerTheme: DividerThemeData(
        color: c.line,
        thickness: DarbSize.hairline,
        space: DarbSize.hairline,
      ),
      iconTheme: IconThemeData(color: c.ink, size: DarbSize.icon),
      appBarTheme: AppBarThemeData(
        backgroundColor: c.background,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge,
        systemOverlayStyle: systemOverlay(brightness),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionColor: c.accent.withValues(alpha: 0.28),
        selectionHandleColor: c.accent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBarrierColor: c.scrim,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: c.line),
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(DarbRadius.sheet),
          ),
        ),
        constraints: const BoxConstraints(maxWidth: DarbSize.pageWidth),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.ink,
        contentTextStyle: text.bodyMedium!.copyWith(color: c.background),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(DarbRadius.control)),
        ),
      ),
    );
  }

  /// Transparent system bars with icons that stay visible on [brightness].
  static SystemUiOverlayStyle systemOverlay(Brightness brightness) {
    final icons = brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      statusBarBrightness: brightness,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarContrastEnforced: false,
    );
  }
}
