import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_choice.dart';
import '../../shared/widgets/darb_loading.dart';
import '../../shared/widgets/darb_mark.dart';
import '../../shared/widgets/darb_notice.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_panel.dart';
import '../../shared/widgets/darb_sheet.dart';
import '../../shared/widgets/darb_text_field.dart';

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
  int _choice = 0;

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
      child: Text(l10n.gallerySample, style: text.headlineSmall),
    );

    return DarbPage(
      title: l10n.aboutGallery,
      onBack: widget.onBack,
      children: [
        const Row(
          children: [
            DarbMark(size: 96),
            SizedBox(width: DarbSpace.xl),
            DarbLoading(size: 96),
          ],
        ),
        const SizedBox(height: DarbSpace.xl),
        DarbSection(
          title: l10n.galleryColours,
          child: Wrap(
            spacing: DarbSpace.sm,
            runSpacing: DarbSpace.sm,
            children: [
              for (final (name, colour) in [
                ('background', c.background),
                ('surface', c.surface),
                ('surfaceRaised', c.surfaceRaised),
                ('line', c.line),
                ('outline', c.outline),
                ('ink', c.ink),
                ('inkMuted', c.inkMuted),
                ('accent', c.accent),
                ('accentInk', c.accentInk),
              ])
                _Swatch(name: name, colour: colour),
            ],
          ),
        ),
        DarbSection(
          title: l10n.galleryType,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final style in [
                text.displaySmall,
                text.headlineMedium,
                text.titleLarge,
                text.bodyLarge,
                text.bodyMedium,
                text.labelMedium,
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: DarbSpace.sm),
                  child: Text(l10n.gallerySample, style: style),
                ),
            ],
          ),
        ),
        DarbSection(
          title: l10n.galleryActions,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: DarbSpace.md,
            children: [
              DarbButton.sign(label: l10n.homePlanTrip, onPressed: openSheet),
              DarbButton.sign(label: l10n.homePlanTrip, onPressed: null),
              DarbButton.outlined(
                label: l10n.retry,
                icon: Icons.refresh_sharp,
                onPressed: openSheet,
              ),
              DarbButton.quiet(label: l10n.cancel, onPressed: openSheet),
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
                hint: l10n.searchHint,
                clearLabel: l10n.searchClear,
              ),
              DarbChoice<int>(
                label: l10n.galleryInputs,
                options: const {0: '1', 1: '2', 2: '3'},
                value: _choice,
                onChanged: (value) => setState(() => _choice = value),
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
              DarbNotice(
                title: l10n.mapPendingTitle,
                body: l10n.mapPendingBody,
              ),
              DarbRowGroup(
                children: [
                  DarbRow(
                    icon: Icons.traffic_sharp,
                    title: l10n.reportTraffic,
                    subtitle: l10n.reportTrafficBody,
                  ),
                  DarbRow(title: l10n.close, onTap: openSheet),
                ],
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
    width: 96,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: colour,
            border: Border.all(color: context.colors.line),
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
