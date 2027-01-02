import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/darb_choice.dart';
import '../../shared/widgets/darb_message.dart';
import '../localization/localization.dart';
import 'settings_controller.dart';

/// The theme setting. It is offered on the map, where it matters while driving,
/// and among the other settings. Rebuild it when [settings] changes.
class ThemeChoice extends StatelessWidget {
  const ThemeChoice({required this.settings, super.key});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DarbChoice<ThemeMode>(
      label: l10n.settingsTheme,
      value: settings.themeMode,
      options: {
        ThemeMode.system: l10n.settingsSystem,
        ThemeMode.light: l10n.settingsLight,
        ThemeMode.dark: l10n.settingsDark,
      },
      onChanged: (mode) =>
          reportIfUnsaved(context, settings.setThemeMode(mode)),
    );
  }
}
