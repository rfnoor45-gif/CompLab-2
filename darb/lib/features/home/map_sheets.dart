import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/settings/appearance_choice.dart';
import '../../app/settings/settings_controller.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_row.dart';
import '../../shared/widgets/darb_sheet.dart';

/// How the map looks, and where its data stands.
Future<void> showMapOptions(
  BuildContext context,
  SettingsController settings,
) => showDarbSheet<void>(
  context,
  title: context.l10n.mapOptions,
  builder: (context) => DarbSheetBody(
    children: [
      const SizedBox(height: DarbSpace.sm),
      DarbHeading(context.l10n.settingsTheme),
      const SizedBox(height: DarbSpace.md),
      AppearanceChoice(settings: settings),
      const SizedBox(height: DarbSpace.xl),
      DarbNotice(title: context.l10n.mapTitle, body: context.l10n.mapDataBody),
    ],
  ),
);

/// Why there is no position, and what to do instead.
Future<void> showLocationUnavailable(
  BuildContext context, {
  required VoidCallback onPickOrigin,
}) => showDarbSheet<void>(
  context,
  title: context.l10n.locationOffTitle,
  builder: (context) => DarbSheetBody(
    children: [
      Text(
        context.l10n.locationOffBody,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: DarbSpace.xl),
      DarbButton.primary(
        label: context.l10n.tripOriginEmpty,
        onPressed: () {
          Navigator.of(context).pop();
          onPickOrigin();
        },
      ),
      const SizedBox(height: DarbSpace.sm),
      DarbButton.quiet(
        label: context.l10n.close,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ],
  ),
);
