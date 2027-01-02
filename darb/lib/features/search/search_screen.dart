import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_icons.dart';
import '../../app/theme/darb_tokens.dart';
import '../../core/utilities/text_input.dart';
import '../../domain/recent_places_controller.dart';
import '../../domain/trip_draft_controller.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_message.dart';
import '../../shared/widgets/darb_name.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_row.dart';
import '../../shared/widgets/darb_text_field.dart';

/// Names one end of the trip.
///
/// Phase 03 puts place results between the field and the recent places. Until
/// then the typed text itself is the only answer, and the screen says so.
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    required this.stop,
    required this.recent,
    required this.onChosen,
    required this.onClose,
    this.current,
    super.key,
  });

  final TripStop stop;
  final RecentPlacesController recent;

  /// The name this stop has now. It is selected, so that typing replaces it and
  /// a tap corrects it.
  final String? current;

  /// Receives a cleaned, non-empty name.
  final ValueChanged<String> onChosen;
  final VoidCallback onClose;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _query = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.current ?? '',
      selection: TextSelection(
        baseOffset: 0,
        extentOffset: widget.current?.length ?? 0,
      ),
    ),
  );

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _choose(String input) {
    final name = cleanTypedText(input);
    if (name.isEmpty) return;
    reportIfUnsaved(context, widget.recent.add(name));
    widget.onChosen(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, hint) = switch (widget.stop) {
      TripStop.origin => (l10n.startTitle, l10n.searchHintOrigin),
      TripStop.destination => (
        l10n.destinationTitle,
        l10n.searchHintDestination,
      ),
    };
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: DarbSize.pageWidth),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    DarbSpace.xs,
                    DarbSpace.xs,
                    DarbSpace.lg,
                    DarbSpace.xs,
                  ),
                  child: Row(
                    children: [
                      DarbIconButton(
                        icon: DarbIcons.arrowLeft,
                        label: l10n.back,
                        onPressed: widget.onClose,
                      ),
                      const SizedBox(width: DarbSpace.xs),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DarbSpace.lg),
                  child: DarbTextField(
                    controller: _query,
                    hint: hint,
                    clearLabel: l10n.searchClear,
                    maxLength: maxPlaceNameLength,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: _choose,
                  ),
                ),
                Expanded(
                  child: ListenableBuilder(
                    listenable: Listenable.merge([_query, widget.recent]),
                    builder: (context, _) =>
                        _results(l10n, cleanTypedText(_query.text)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _results(AppLocalizations l10n, String typed) {
    final recent = widget.recent;
    final isNew = typed.isNotEmpty && typed != widget.current;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        DarbSpace.lg,
        DarbSpace.md,
        DarbSpace.lg,
        DarbSpace.xl,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (isNew) ...[
          DarbGroup(
            children: [
              DarbRow(
                icon: DarbIcons.mapPinFill,
                title: typed,
                titleIsName: true,
                subtitle: switch (widget.stop) {
                  TripStop.origin => l10n.searchUseAsOrigin,
                  TripStop.destination => l10n.searchUseAsDestination,
                },
                onTap: () => _choose(typed),
              ),
            ],
          ),
          const SizedBox(height: DarbSpace.md),
        ],
        DarbNotice(body: l10n.searchPending),
        DarbSection(
          title: l10n.recentTitle,
          child: DarbGroup(
            indent: DarbRows.iconIndent,
            children: [
              if (recent.items.isEmpty)
                DarbEmptyState(
                  icon: DarbIcons.clockCounterClockwise,
                  title: l10n.recentEmptyTitle,
                  body: recent.isAllowed
                      ? l10n.recentEmptyBody
                      : l10n.recentOffBody,
                ),
              for (final name in recent.items)
                DarbRow(
                  icon: DarbIcons.clockCounterClockwise,
                  title: name,
                  titleIsName: true,
                  onTap: () => _choose(name),
                  trailing: DarbIconButton(
                    icon: DarbIcons.x,
                    label: l10n.recentRemove(name.isolated),
                    onPressed: () =>
                        reportIfUnsaved(context, recent.remove(name)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
