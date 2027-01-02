import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/settings/settings_controller.dart';
import '../../app/settings/theme_choice.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_sheet.dart';
import '../../shared/widgets/darb_status.dart';

/// How the map looks, and where its data stands.
Future<void> showMapOptions(
  BuildContext context,
  SettingsController settings,
) => showDarbSheet<void>(
  context,
  title: context.l10n.mapOptions,
  builder: (context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) {
      final l10n = context.l10n;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: DarbSpace.sm),
          Text(
            l10n.mapAppearance,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: DarbSpace.sm),
          ThemeChoice(settings: settings),
          const SizedBox(height: DarbSpace.lg),
          DarbNotice(title: l10n.mapDataTitle, body: l10n.mapDataBody),
        ],
      );
    },
  ),
);

/// Why there is no position, and what to do instead.
Future<void> showLocationUnavailable(
  BuildContext context, {
  required VoidCallback onPickOrigin,
}) => showDarbSheet<void>(
  context,
  title: context.l10n.locationOffTitle,
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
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
