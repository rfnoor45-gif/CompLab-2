import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/darb_message.dart';
import '../../shared/widgets/darb_surface.dart';
import '../localization/localization.dart';
import '../theme/darb_colors.dart';
import '../theme/darb_tokens.dart';
import 'settings_controller.dart';

/// The theme setting, as three small pictures of DARB. It is offered on the map,
/// where it matters while driving, and among the other settings.
class AppearanceChoice extends StatelessWidget {
  const AppearanceChoice({required this.settings, super.key});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) {
      final l10n = context.l10n;
      final options = [
        for (final (mode, label) in [
          (ThemeMode.system, l10n.settingsSystem),
          (ThemeMode.light, l10n.settingsLight),
          (ThemeMode.dark, l10n.settingsDark),
        ])
          _Option(
            mode: mode,
            label: label,
            selected: settings.themeMode == mode,
            onTap: () => reportIfUnsaved(context, settings.setThemeMode(mode)),
          ),
      ];
      return Semantics(
        container: true,
        explicitChildNodes: true,
        label: l10n.settingsTheme,
        child: context.stacksForText
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: DarbSpace.sm,
                children: options,
              )
            : Row(
                spacing: DarbSpace.md,
                children: [
                  for (final option in options) Expanded(child: option),
                ],
              ),
      );
    },
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.mode,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final picture = AnimatedContainer(
      duration: context.motion(DarbMotion.quick),
      width: context.stacksForText ? 96 : null,
      height: 72,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        border: Border.all(
          color: selected ? c.ink : c.line,
          width: selected ? 2 : 1,
        ),
        borderRadius: const BorderRadius.all(Radius.circular(DarbRadius.md)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(DarbRadius.sm)),
        child: Row(
          children: [
            if (mode != ThemeMode.dark)
              const Expanded(child: _Picture(DarbColors.light)),
            if (mode != ThemeMode.light)
              const Expanded(child: _Picture(DarbColors.dark)),
          ],
        ),
      ),
    );
    final name = Text(
      label,
      style: Theme.of(context).textTheme.titleSmall!
          .copyWith(color: selected ? c.ink : c.inkMuted),
    );

    return MergeSemantics(
      child: Semantics(
        button: true,
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: DarbPressable(
          child: InkWell(
            onTap: onTap,
            borderRadius: const BorderRadius.all(
              Radius.circular(DarbRadius.md),
            ),
            child: context.stacksForText
                ? Row(
                    children: [
                      picture,
                      const SizedBox(width: DarbSpace.lg),
                      Expanded(child: name),
                    ],
                  )
                : Column(
                    children: [
                      picture,
                      const SizedBox(height: DarbSpace.sm),
                      name,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// The home screen in four rectangles: land, sheet, search and a line of text.
class _Picture extends StatelessWidget {
  const _Picture(this.colours);

  final DarbColors colours;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: colours.mapLand,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(flex: 2),
        Expanded(
          flex: 5,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: colours.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: colours.solid,
                    borderRadius: const BorderRadius.all(Radius.circular(3)),
                  ),
                ),
                const SizedBox(height: 6),
                FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 0.6,
                  child: Container(height: 3, color: colours.outline),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
