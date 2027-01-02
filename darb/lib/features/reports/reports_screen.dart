import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_status.dart';
import '../../shared/widgets/darb_surface.dart';

/// What reporting will cover. Nothing here can be tapped until Phase 07 makes it
/// work, and nothing looks as if it could.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    return DarbPage(
      title: l10n.reportsTitle,
      children: [
        DarbNotice(
          title: l10n.reportsPendingTitle,
          body: l10n.reportsPendingBody,
        ),
        DarbSection(
          title: l10n.reportsPlanned,
          child: _CategoryGrid(
            categories: [
              _Category(
                icon: Icons.traffic_rounded,
                tone: c.trafficTone,
                title: l10n.reportTraffic,
                body: l10n.reportTrafficBody,
              ),
              _Category(
                icon: Icons.car_crash_rounded,
                tone: c.accentTone,
                title: l10n.reportAccident,
                body: l10n.reportAccidentBody,
              ),
              _Category(
                icon: Icons.warning_rounded,
                tone: c.hazardTone,
                title: l10n.reportHazard,
                body: l10n.reportHazardBody,
              ),
              _Category(
                icon: Icons.block_rounded,
                tone: c.closureTone,
                title: l10n.reportClosure,
                body: l10n.reportClosureBody,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Two columns of equal cards, or one when the text needs the width.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories});

  final List<Widget> categories;

  @override
  Widget build(BuildContext context) {
    final columns = context.stacksForText ? 1 : 2;
    return Column(
      spacing: DarbSpace.md,
      children: [
        for (var i = 0; i < categories.length; i += columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: DarbSpace.md,
              children: [
                for (final category in categories.skip(i).take(columns))
                  Expanded(child: category),
              ],
            ),
          ),
      ],
    );
  }
}

class _Category extends StatelessWidget {
  const _Category({
    required this.icon,
    required this.tone,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final DarbTone tone;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: DarbSurface(
        child: Padding(
          padding: const EdgeInsets.all(DarbSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DarbIconTile(icon: icon, tone: tone),
              const SizedBox(height: DarbSpace.md),
              Text(title, style: text.titleMedium),
              const SizedBox(height: DarbSpace.xs),
              Text(body, style: text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
