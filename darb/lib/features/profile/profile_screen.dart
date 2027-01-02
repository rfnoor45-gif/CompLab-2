import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/settings/settings_controller.dart';
import '../../app/theme/darb_tokens.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_info.dart';
import '../../shared/widgets/darb_choice.dart';
import '../../shared/widgets/darb_mark.dart';
import '../../shared/widgets/darb_message.dart';
import '../../shared/widgets/darb_notice.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_panel.dart';
import '../../shared/widgets/darb_sheet.dart';
import '../search/recent_searches_controller.dart';

/// Account state and the settings kept on this device.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    required this.config,
    required this.settings,
    required this.recent,
    required this.onOpenGallery,
    super.key,
  });

  final AppConfig config;
  final SettingsController settings;
  final RecentSearchesController recent;
  final VoidCallback onOpenGallery;

  Future<void> _reportIfUnsaved(
    BuildContext context,
    Future<bool> saving,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.saveFailed;
    if (!await saving) showDarbMessageOn(messenger, message);
  }

  Future<void> _clearRecent(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await confirmWithSheet(
      context,
      title: l10n.clearRecentTitle,
      body: l10n.clearRecentBody,
      confirmLabel: l10n.clearRecentConfirm,
    );
    if (confirmed && context.mounted) {
      await _reportIfUnsaved(context, recent.clear());
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([settings, recent]),
    builder: (context, _) {
      final l10n = context.l10n;
      final recentCount = recent.items.length;
      return DarbPage(
        title: l10n.profileTitle,
        children: [
          DarbSection(
            title: l10n.settingsTheme,
            child: DarbChoice<ThemeMode>(
              label: l10n.settingsTheme,
              value: settings.themeMode,
              options: {
                ThemeMode.system: l10n.settingsSystem,
                ThemeMode.light: l10n.settingsLight,
                ThemeMode.dark: l10n.settingsDark,
              },
              onChanged: (mode) =>
                  _reportIfUnsaved(context, settings.setThemeMode(mode)),
            ),
          ),
          DarbSection(
            title: l10n.settingsLanguage,
            child: DarbChoice<LanguagePreference>(
              label: l10n.settingsLanguage,
              value: settings.language,
              // Languages are named in themselves, so that anyone who lands in
              // the wrong one can find the way back.
              options: {
                LanguagePreference.system: l10n.settingsSystem,
                LanguagePreference.arabic: 'العربية',
                LanguagePreference.english: 'English',
              },
              onChanged: (language) =>
                  _reportIfUnsaved(context, settings.setLanguage(language)),
            ),
          ),
          DarbSection(
            title: l10n.profileAccount,
            child: DarbNotice(
              title: l10n.profileAccountTitle,
              body: l10n.profileAccountBody,
            ),
          ),
          DarbSection(
            title: l10n.settingsData,
            child: DarbRowGroup(
              children: [
                DarbRow(
                  icon: Icons.history_sharp,
                  title: l10n.settingsClearRecent,
                  subtitle: l10n.settingsRecentCount(recentCount),
                  onTap: recentCount == 0 ? null : () => _clearRecent(context),
                ),
              ],
            ),
          ),
          DarbSection(
            title: l10n.settingsAbout,
            child: DarbRowGroup(
              children: [
                DarbRow(title: l10n.aboutVersion, subtitle: AppInfo.version),
                if (config.showsDeveloperTools) ...[
                  DarbRow(
                    title: l10n.aboutEnvironment,
                    subtitle: config.environment.name,
                  ),
                  DarbRow(
                    title: l10n.aboutGallery,
                    onTap: onOpenGallery,
                    opensPage: true,
                  ),
                ],
                DarbRow(
                  title: l10n.aboutLicences,
                  opensPage: true,
                  onTap: () => showLicensePage(
                    context: context,
                    useRootNavigator: true,
                    applicationName: l10n.appName,
                    applicationVersion: AppInfo.version,
                    applicationIcon: const Padding(
                      padding: EdgeInsets.all(DarbSpace.md),
                      child: DarbMark(size: 56),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}
