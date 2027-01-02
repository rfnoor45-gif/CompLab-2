import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import 'darb_button.dart';

/// Slides a sheet over the current screen, including the navigation bar. It
/// closes with a drag, a tap outside, or back.
Future<T?> showDarbSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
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
        DarbSpace.xl,
        DarbSpace.md,
        DarbSpace.xl,
        DarbSpace.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: context.colors.line,
                borderRadius: const BorderRadius.all(Radius.circular(2)),
              ),
            ),
          ),
          const SizedBox(height: DarbSpace.xl),
          Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: DarbSpace.sm),
          builder(context),
        ],
      ),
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
    title: title,
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(body, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: DarbSpace.xl),
        DarbButton.primary(
          label: confirmLabel,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: DarbSpace.sm),
        DarbButton.quiet(
          label: context.l10n.cancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
