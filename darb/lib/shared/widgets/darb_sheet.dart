import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_icons.dart';
import '../../app/theme/darb_tokens.dart';
import 'darb_button.dart';
import 'darb_row.dart';

/// The bar at the top of everything that can be dragged.
class DarbGrabber extends StatelessWidget {
  const DarbGrabber({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 4,
    decoration: BoxDecoration(
      color: context.colors.line,
      borderRadius: const BorderRadius.all(Radius.circular(2)),
    ),
  );
}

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
      padding: const EdgeInsets.symmetric(vertical: DarbSpace.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: DarbGrabber()),
          const SizedBox(height: DarbSpace.xl),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DarbSpace.lg),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          const SizedBox(height: DarbSpace.sm),
          builder(context),
        ],
      ),
    ),
  ),
);

/// Body of a sheet that is not made of rows: keeps the page margin.
class DarbSheetBody extends StatelessWidget {
  const DarbSheetBody({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: DarbSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

/// Picks one of a few named options. Completes with null when dismissed.
Future<T?> showDarbPicker<T>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  required T value,
}) => showDarbSheet<T>(
  context,
  title: title,
  builder: (context) => DarbRows(
    children: [
      for (final MapEntry(:key, value: label) in options.entries)
        Semantics(
          inMutuallyExclusiveGroup: true,
          checked: key == value,
          child: DarbRow(
            title: label,
            trailing: key == value
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: DarbSpace.md),
                    child: ExcludeSemantics(child: Icon(DarbIcons.check)),
                  )
                : null,
            onTap: () => Navigator.of(context).pop(key),
          ),
        ),
    ],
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
    builder: (context) => DarbSheetBody(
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
