import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_icons.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_loading.dart';
import '../../shared/widgets/darb_logo.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_row.dart';
import '../../shared/widgets/darb_sheet.dart';
import '../../shared/widgets/darb_surface.dart';
import '../../shared/widgets/darb_text_field.dart';
import '../../shared/widgets/route_line.dart';

/// Every shared component on one page, for checking a change in both themes and
/// both languages. Not part of production builds.
class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  State<DesignGalleryScreen> createState() => _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends State<DesignGalleryScreen> {
  final TextEditingController _text = TextEditingController();
  bool _switch = true;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    void openSheet() => showDarbSheet<void>(
      context,
      title: l10n.gallerySample,
      builder: (context) =>
          DarbSheetBody(children: [DarbNotice(body: l10n.tripRoutesBody)]),
    );

    return DarbPage(
      title: l10n.aboutGallery,
      onBack: widget.onBack,
      children: [
        DarbSection(
          title: l10n.galleryLogo,
          child: const Wrap(
            spacing: DarbSpace.xxl,
            runSpacing: DarbSpace.lg,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DarbLogo.lockup(height: 40),
              DarbLogo.mark(height: 40),
              DarbLogo.mark(height: 20),
              DarbLoading(size: 40),
            ],
          ),
        ),
        DarbSection(
          title: l10n.galleryColours,
          child: Wrap(
            spacing: DarbSpace.sm,
            runSpacing: DarbSpace.sm,
            children: [
              for (final (name, colour) in [
                ('page', c.page),
                ('surface', c.surface),
                ('field', c.field),
                ('line', c.line),
                ('outline', c.outline),
                ('ink', c.ink),
                ('inkMuted', c.inkMuted),
                ('solid', c.solid),
                ('accent', c.accent),
                ('mapLand', c.mapLand),
                ('mapRoad', c.mapRoad),
                ('mapEdge', c.mapEdge),
              ])
                _Swatch(name: name, colour: colour),
            ],
          ),
        ),
        DarbSection(
          title: l10n.galleryType,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: DarbSpace.sm,
            children: [
              for (final style in [
                text.displaySmall,
                text.headlineSmall,
                text.titleLarge,
                text.titleMedium,
                text.titleSmall,
                text.bodyLarge,
                text.bodyMedium,
                text.bodySmall,
                text.labelSmall,
              ])
                Text(l10n.gallerySample, style: style),
            ],
          ),
        ),
        DarbSection(
          title: l10n.galleryActions,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DarbSpace.md,
            children: [
              DarbButton.primary(
                label: l10n.tripPlanRoute,
                onPressed: openSheet,
              ),
              DarbButton.secondary(label: l10n.retry, onPressed: openSheet),
              DarbButton.quiet(label: l10n.cancel, onPressed: openSheet),
              DarbButton.primary(label: l10n.tripPlanRoute, onPressed: null),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: DarbMapControls(
                  controls: [
                    (
                      icon: DarbIcons.stack,
                      label: l10n.mapOptions,
                      onPressed: openSheet,
                    ),
                    (
                      icon: DarbIcons.arrowsOut,
                      label: l10n.mapExpand,
                      onPressed: openSheet,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        DarbSection(
          title: l10n.galleryInputs,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DarbSpace.md,
            children: [
              DarbTextField(
                controller: _text,
                hint: l10n.searchHintDestination,
                clearLabel: l10n.searchClear,
              ),
              DarbGroup(
                children: [
                  DarbSwitchRow(
                    icon: DarbIcons.bookmarkSimple,
                    title: l10n.settingsKeepRecent,
                    value: _switch,
                    onChanged: (value) => setState(() => _switch = value),
                  ),
                ],
              ),
            ],
          ),
        ),
        DarbSection(
          title: l10n.gallerySurfaces,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DarbSpace.md,
            children: [
              DarbNotice(title: l10n.mapTitle, body: l10n.mapStatus),
              DarbGroup(
                indent: DarbRows.tileIndent,
                children: [
                  for (final (icon, tone, title) in [
                    (
                      DarbIcons.trafficSignalFill,
                      c.trafficTone,
                      l10n.reportTraffic,
                    ),
                    (DarbIcons.sirenFill, c.accidentTone, l10n.reportAccident),
                    (DarbIcons.warningFill, c.hazardTone, l10n.reportHazard),
                    (
                      DarbIcons.barricadeFill,
                      c.closureTone,
                      l10n.reportClosure,
                    ),
                  ])
                    DarbRow(
                      leading: DarbIconTile(icon: icon, tone: tone),
                      title: title,
                      onTap: openSheet,
                      opensMore: true,
                    ),
                ],
              ),
              DarbGroup(
                children: [
                  DarbEmptyState(
                    icon: DarbIcons.clockCounterClockwise,
                    title: l10n.recentEmptyTitle,
                    body: l10n.recentEmptyBody,
                  ),
                ],
              ),
              DarbSurface(
                child: RouteSteps(
                  steps: [
                    l10n.reportsStepChoose,
                    l10n.reportsStepPlace,
                    l10n.reportsStepConfirm,
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.colour});

  final String name;
  final Color colour;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: MediaQuery.textScalerOf(context).scale(96),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: colour,
            border: Border.all(color: context.colors.line),
            borderRadius: const BorderRadius.all(
              Radius.circular(DarbRadius.sm),
            ),
          ),
        ),
        // Token names are code, so they always read left to right.
        Text(
          name,
          textDirection: TextDirection.ltr,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    ),
  );
}
