import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_notice.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_panel.dart';

/// Explains what reporting will cover. Nothing here can be tapped until Phase
/// 07 makes it work.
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
        const SizedBox(height: DarbSpace.xxl),
        DarbSection(
          title: l10n.reportsPlanned,
          child: DarbRowGroup(
            children: [
              DarbRow(
                icon: Icons.traffic_sharp,
                title: l10n.reportTraffic,
                subtitle: l10n.reportTrafficBody,
              ),
              DarbRow(
                icon: Icons.car_crash_sharp,
                title: l10n.reportAccident,
                subtitle: l10n.reportAccidentBody,
              ),
              DarbRow(
                icon: Icons.warning_amber_sharp,
                title: l10n.reportHazard,
                subtitle: l10n.reportHazardBody,
              ),
              DarbRow(
                icon: Icons.block_sharp,
                title: l10n.reportClosure,
                subtitle: l10n.reportClosureBody,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
