import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'darb_colors.dart';
import 'darb_icons.dart';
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
    // selection) still pick up the right colours from here.
    final scheme =
        ColorScheme.fromSeed(
          seedColor: c.accent,
          brightness: brightness,
        ).copyWith(
          primary: c.ink,
          onPrimary: c.page,
          secondary: c.ink,
          onSecondary: c.page,
          error: c.accidentTone.ink,
          surface: c.surface,
          onSurface: c.ink,
          onSurfaceVariant: c.inkMuted,
          surfaceContainerLowest: c.page,
          surfaceContainerLow: c.surface,
          surfaceContainer: c.surface,
          surfaceContainerHigh: c.field,
          surfaceContainerHighest: c.field,
          outline: c.outline,
          outlineVariant: c.line,
          surfaceTint: Colors.transparent,
          scrim: c.scrim,
        );

    Color on(
      Set<WidgetState> states, {
      required Color yes,
      required Color no,
    }) => states.contains(WidgetState.selected) ? yes : no;

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      extensions: [c],
      fontFamily: DarbTypography.latin,
      fontFamilyFallback: const [DarbTypography.arabicText],
      textTheme: text,
      scaffoldBackgroundColor: c.page,
      canvasColor: c.page,
      // Touch targets keep their size on every platform.
      visualDensity: VisualDensity.standard,
      // Flat press feedback: no ripple shaders on mid-range GPUs.
      splashFactory: NoSplash.splashFactory,
      highlightColor: c.ink.withValues(alpha: 0.06),
      hoverColor: c.ink.withValues(alpha: 0.04),
      focusColor: c.ink.withValues(alpha: 0.10),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(DarbIcons.arrowLeft),
      ),
      dividerTheme: DividerThemeData(
        color: c.line,
        thickness: DarbSize.hairline,
        space: DarbSize.hairline,
      ),
      iconTheme: IconThemeData(color: c.ink, size: DarbSize.icon),
      appBarTheme: AppBarThemeData(
        backgroundColor: c.page,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge,
        systemOverlayStyle: systemOverlay(brightness),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith(
          (states) => on(states, yes: c.solid, no: Colors.transparent),
        ),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => on(states, yes: c.onSolid, no: c.outline),
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => on(states, yes: c.solid, no: c.outline),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionColor: c.accent.withValues(alpha: 0.24),
        selectionHandleColor: c.accent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBarrierColor: c.scrim,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(DarbRadius.xl),
          ),
        ),
        constraints: const BoxConstraints(maxWidth: DarbSize.pageWidth),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.solid,
        contentTextStyle: text.bodyMedium!.copyWith(color: c.onSolid),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(DarbRadius.md)),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.solid,
          borderRadius: const BorderRadius.all(Radius.circular(DarbRadius.sm)),
        ),
        textStyle: text.bodySmall!.copyWith(color: c.onSolid),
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
