import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_tokens.dart';
import 'darb_button.dart';

/// Slides a sheet over the current screen, including the navigation bar.
Future<T?> showDarbSheet<T>(BuildContext context, {required Widget child}) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: AnimationStyle(
        duration: context.motion(DarbMotion.standard),
        reverseDuration: context.motion(DarbMotion.quick),
        curve: DarbMotion.curve,
      ),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            DarbSpace.lg,
            DarbSpace.xl,
            DarbSpace.lg,
            DarbSpace.lg,
          ),
          child: child,
        ),
      ),
    );

/// Asks before something that can't be undone. True only when confirmed.
Future<bool> confirmWithSheet(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  final confirmed = await showDarbSheet<bool>(
    context,
    child: Builder(
      builder: (context) {
        final text = Theme.of(context).textTheme;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: text.headlineSmall),
            ),
            const SizedBox(height: DarbSpace.sm),
            Text(body, style: text.bodyMedium),
            const SizedBox(height: DarbSpace.xl),
            DarbButton.outlined(
              label: confirmLabel,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: DarbSpace.sm),
            DarbButton.quiet(
              label: context.l10n.cancel,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        );
      },
    ),
  );
  return confirmed ?? false;
}
