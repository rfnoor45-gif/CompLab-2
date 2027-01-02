import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/settings/settings_controller.dart';
import '../../app/settings/theme_choice.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_info.dart';
import '../../shared/widgets/darb_choice.dart';
import '../../shared/widgets/darb_list.dart';
import '../../shared/widgets/darb_mark.dart';
import '../../shared/widgets/darb_message.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_sheet.dart';
import '../../shared/widgets/darb_surface.dart';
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

  Future<void> _clearRecent(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await confirmWithSheet(
      context,
      title: l10n.clearRecentTitle,
      body: l10n.clearRecentBody,
      confirmLabel: l10n.clearRecentConfirm,
    );
    if (confirmed && context.mounted) {
      await reportIfUnsaved(context, recent.clear());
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
          const _GuestCard(),
          DarbSection(
            title: l10n.settingsPreferences,
            child: DarbGroup(
              children: [
                _ChoiceRow(
                  title: l10n.settingsLanguage,
                  child: DarbChoice<LanguagePreference>(
                    label: l10n.settingsLanguage,
                    value: settings.language,
                    // Languages are named in themselves, so that anyone who
                    // lands in the wrong one can find the way back.
                    options: {
                      LanguagePreference.system: l10n.settingsSystem,
                      LanguagePreference.arabic: 'العربية',
                      LanguagePreference.english: 'English',
                    },
                    onChanged: (language) => reportIfUnsaved(
                      context,
                      settings.setLanguage(language),
                    ),
                  ),
                ),
                _ChoiceRow(
                  title: l10n.settingsTheme,
                  child: ThemeChoice(settings: settings),
                ),
              ],
            ),
          ),
          DarbSection(
            title: l10n.settingsPrivacy,
            child: DarbGroup(
              children: [
                DarbSwitchRow(
                  title: l10n.settingsKeepRecent,
                  subtitle: l10n.settingsKeepRecentBody,
                  value: settings.keepsRecent,
                  onChanged: (value) =>
                      reportIfUnsaved(context, settings.setKeepsRecent(value)),
                ),
                DarbRow(
                  title: l10n.settingsClearRecent,
                  subtitle: l10n.settingsRecentCount(recentCount),
                  onTap: recentCount == 0 ? null : () => _clearRecent(context),
                  opensPage: recentCount > 0,
                ),
                DarbRow(
                  title: l10n.privacyNoCollection,
                  subtitle: l10n.privacyNoCollectionBody,
                ),
              ],
            ),
          ),
          DarbSection(
            title: l10n.settingsAbout,
            child: DarbGroup(
              children: [
                DarbRow(title: l10n.aboutVersion, value: AppInfo.version),
                if (config.showsDeveloperTools) ...[
                  DarbRow(
                    title: l10n.aboutEnvironment,
                    value: config.environment.name,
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

class _GuestCard extends StatelessWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return DarbSurface(
      child: Padding(
        padding: const EdgeInsets.all(DarbSpace.lg),
        child: Row(
          children: [
            ExcludeSemantics(
              child: CircleAvatar(
                radius: 28,
                backgroundColor: context.colors.field,
                child: Icon(
                  Icons.person_rounded,
                  size: 28,
                  color: context.colors.inkMuted,
                ),
              ),
            ),
            const SizedBox(width: DarbSpace.lg),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.profileGuest, style: text.titleLarge),
                    Text(l10n.profileGuestBody, style: text.bodySmall),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A setting whose options are all shown below its name.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(DarbSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The group says its own name to screen readers.
        ExcludeSemantics(
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        const SizedBox(height: DarbSpace.sm),
        child,
      ],
    ),
  );
}
