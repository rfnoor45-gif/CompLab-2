import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/settings/appearance_choice.dart';
import '../../app/settings/settings_controller.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_icons.dart';
import '../../app/theme/darb_tokens.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_info.dart';
import '../../domain/recent_places_controller.dart';
import '../../shared/widgets/darb_logo.dart';
import '../../shared/widgets/darb_message.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_row.dart';
import '../../shared/widgets/darb_sheet.dart';
import '../../shared/widgets/darb_surface.dart';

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
  final RecentPlacesController recent;
  final VoidCallback onOpenGallery;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DarbPage(
      title: l10n.profileTitle,
      children: [
        const _Account(),
        DarbSection(
          title: l10n.settingsTheme,
          child: AppearanceChoice(settings: settings),
        ),
        DarbSection(
          title: l10n.settingsLanguage,
          child: ListenableBuilder(
            listenable: settings,
            builder: (context, _) => _language(context),
          ),
        ),
        DarbSection(
          title: l10n.settingsPrivacy,
          child: ListenableBuilder(
            listenable: Listenable.merge([settings, recent]),
            builder: (context, _) => _privacy(context),
          ),
        ),
        DarbSection(title: l10n.settingsAbout, child: _about(context)),
      ],
    );
  }

  Widget _language(BuildContext context) {
    final l10n = context.l10n;
    // Languages are named in themselves, so that anyone who lands in the wrong
    // one can find the way back.
    final names = {
      LanguagePreference.system: l10n.settingsSystem,
      LanguagePreference.arabic: 'العربية',
      LanguagePreference.english: 'English',
    };
    return DarbGroup(
      children: [
        DarbRow(
          icon: DarbIcons.translate,
          title: names[settings.language]!,
          opensMore: true,
          onTap: () async {
            final chosen = await showDarbPicker(
              context,
              title: l10n.settingsLanguage,
              options: names,
              value: settings.language,
            );
            if (chosen != null && context.mounted) {
              await reportIfUnsaved(context, settings.setLanguage(chosen));
            }
          },
        ),
      ],
    );
  }

  Widget _privacy(BuildContext context) {
    final l10n = context.l10n;
    final count = recent.items.length;
    return DarbGroup(
      indent: DarbRows.iconIndent,
      children: [
        DarbSwitchRow(
          icon: DarbIcons.bookmarkSimple,
          title: l10n.settingsKeepRecent,
          subtitle: l10n.settingsKeepRecentBody,
          value: settings.keepsRecent,
          onChanged: (value) =>
              reportIfUnsaved(context, settings.setKeepsRecent(value)),
        ),
        DarbRow(
          icon: DarbIcons.trash,
          title: l10n.settingsClearRecent,
          subtitle: l10n.settingsRecentCount(count),
          onTap: count == 0 ? null : () => _clearRecent(context),
          opensMore: count > 0,
        ),
        DarbRow(
          icon: DarbIcons.shieldCheck,
          title: l10n.privacyNoCollection,
          subtitle: l10n.privacyNoCollectionBody,
        ),
      ],
    );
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
      await reportIfUnsaved(context, recent.clear());
    }
  }

  Widget _about(BuildContext context) {
    final l10n = context.l10n;
    return DarbGroup(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(
            horizontal: DarbSpace.lg,
            vertical: DarbSpace.xl,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: DarbLogo.lockup(),
          ),
        ),
        DarbRow(title: l10n.aboutVersion, value: AppInfo.version),
        if (config.showsDeveloperTools) ...[
          DarbRow(title: l10n.aboutEnvironment, value: config.environment.name),
          DarbRow(
            title: l10n.aboutGallery,
            onTap: onOpenGallery,
            opensMore: true,
          ),
        ],
        DarbRow(
          title: l10n.aboutLicences,
          opensMore: true,
          onTap: () => showLicensePage(
            context: context,
            useRootNavigator: true,
            applicationName: l10n.appName,
            applicationVersion: AppInfo.version,
            applicationIcon: const Padding(
              padding: EdgeInsets.all(DarbSpace.md),
              child: DarbLogo.mark(height: 48),
            ),
          ),
        ),
      ],
    );
  }
}

class _Account extends StatelessWidget {
  const _Account();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return DarbSurface(
      child: Padding(
        padding: const EdgeInsets.all(DarbSpace.lg),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: c.field,
                borderRadius: const BorderRadius.all(
                  Radius.circular(DarbRadius.md),
                ),
              ),
              child: ExcludeSemantics(
                child: Icon(DarbIcons.userFill, size: 28, color: c.inkMuted),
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
