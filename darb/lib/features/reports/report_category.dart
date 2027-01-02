import 'package:flutter/widgets.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_icons.dart';

/// What drivers will report. Phase 07 attaches sending to these, so their names,
/// icons and colours are settled here.
enum ReportCategory {
  traffic(DarbIcons.trafficSignalFill),
  accident(DarbIcons.sirenFill),
  hazard(DarbIcons.warningFill),
  closure(DarbIcons.barricadeFill);

  const ReportCategory(this.icon);

  final IconData icon;

  DarbTone tone(DarbColors colours) => switch (this) {
    traffic => colours.trafficTone,
    accident => colours.accidentTone,
    hazard => colours.hazardTone,
    closure => colours.closureTone,
  };

  String title(AppLocalizations l10n) => switch (this) {
    traffic => l10n.reportTraffic,
    accident => l10n.reportAccident,
    hazard => l10n.reportHazard,
    closure => l10n.reportClosure,
  };

  String summary(AppLocalizations l10n) => switch (this) {
    traffic => l10n.reportTrafficBody,
    accident => l10n.reportAccidentBody,
    hazard => l10n.reportHazardBody,
    closure => l10n.reportClosureBody,
  };

  /// What belongs in this category, one per line.
  List<String> examples(AppLocalizations l10n) => switch (this) {
    traffic => [
      l10n.reportTrafficSlow,
      l10n.reportTrafficStanding,
      l10n.reportTrafficQueue,
    ],
    accident => [
      l10n.reportAccidentCrash,
      l10n.reportAccidentStopped,
      l10n.reportAccidentEmergency,
    ],
    hazard => [
      l10n.reportHazardSurface,
      l10n.reportHazardWater,
      l10n.reportHazardObstacle,
    ],
    closure => [
      l10n.reportClosureRoad,
      l10n.reportClosureBridge,
      l10n.reportClosureLane,
    ],
  };
}
