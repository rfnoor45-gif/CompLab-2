import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_row.dart';
import '../../shared/widgets/darb_sheet.dart';
import '../../shared/widgets/darb_surface.dart';
import '../../shared/widgets/route_line.dart';
import 'report_category.dart';

/// What can be reported and how it will work. Each category opens to show what
/// belongs in it. Sending arrives in Phase 07, and the screen says so first.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DarbPage(
      title: l10n.reportsTitle,
      children: [
        DarbNotice(
          title: l10n.reportsPendingTitle,
          body: l10n.reportsPendingBody,
        ),
        DarbSection(
          title: l10n.reportsPlanned,
          child: DarbGroup(
            indent: DarbRows.tileIndent,
            children: [
              for (final category in ReportCategory.values)
                DarbRow(
                  leading: DarbIconTile(
                    icon: category.icon,
                    tone: category.tone(context.colors),
                  ),
                  title: category.title(l10n),
                  subtitle: category.summary(l10n),
                  onTap: () => _showCategory(context, category),
                  opensMore: true,
                ),
            ],
          ),
        ),
        DarbSection(
          title: l10n.reportsHow,
          child: DarbSurface(
            child: RouteSteps(
              steps: [
                l10n.reportsStepChoose,
                l10n.reportsStepPlace,
                l10n.reportsStepConfirm,
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showCategory(BuildContext context, ReportCategory category) =>
      showDarbSheet<void>(
        context,
        title: category.title(context.l10n),
        builder: (context) {
          final l10n = context.l10n;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DarbSheetBody(children: [DarbHeading(l10n.reportsCovers)]),
              DarbRows(
                children: [
                  for (final example in category.examples(l10n))
                    DarbRow(title: example),
                ],
              ),
              const SizedBox(height: DarbSpace.sm),
              DarbSheetBody(
                children: [
                  DarbNotice(body: l10n.reportsPendingBody),
                  const SizedBox(height: DarbSpace.lg),
                  DarbButton.secondary(
                    label: l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ],
          );
        },
      );
}
