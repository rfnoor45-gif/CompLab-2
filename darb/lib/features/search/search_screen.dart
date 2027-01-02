import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import '../../core/utilities/text_input.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_list.dart';
import '../../shared/widgets/darb_message.dart';
import '../../shared/widgets/darb_name.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_status.dart';
import '../../shared/widgets/darb_surface.dart';
import '../../shared/widgets/darb_text_field.dart';
import 'recent_searches_controller.dart';

/// Which end of the trip the search fills in.
enum SearchPurpose { origin, destination }

/// The search shell.
///
/// Phase 03 puts place results between the field and the recent places. Until
/// then the typed text itself is the only answer, and the screen says so.
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    required this.purpose,
    required this.recent,
    required this.onChosen,
    required this.onClose,
    super.key,
  });

  final SearchPurpose purpose;
  final RecentSearchesController recent;

  /// Receives a cleaned, non-empty name.
  final ValueChanged<String> onChosen;
  final VoidCallback onClose;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _query = TextEditingController();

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
                    DarbSpace.sm,
                    DarbSpace.sm,
                    DarbSpace.lg,
                    DarbSpace.sm,
                  ),
                  child: Row(
                    children: [
                      DarbIconButton(
                        icon: Icons.arrow_back_rounded,
                        label: l10n.back,
                        onPressed: widget.onClose,
                      ),
                      const SizedBox(width: DarbSpace.xs),
                      Expanded(
                        child: DarbTextField(
                          controller: _query,
                          hint: switch (widget.purpose) {
                            SearchPurpose.origin => l10n.searchHintOrigin,
                            SearchPurpose.destination =>
                              l10n.searchHintDestination,
                          },
                          clearLabel: l10n.searchClear,
                          maxLength: maxPlaceNameLength,
                          autofocus: true,
                          textInputAction: TextInputAction.done,
                          onSubmitted: _choose,
                        ),
                      ),
                    ],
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
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        DarbSpace.lg,
        DarbSpace.sm,
        DarbSpace.lg,
        DarbSpace.xl,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (typed.isNotEmpty) ...[
          DarbGroup(
            children: [
              DarbRow(
                leading: DarbIconTile(
                  icon: Icons.place_rounded,
                  tone: context.colors.accentTone,
                ),
                title: typed,
                titleIsName: true,
                subtitle: switch (widget.purpose) {
                  SearchPurpose.origin => l10n.searchUseAsOrigin,
                  SearchPurpose.destination => l10n.searchUseAsDestination,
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
          child: recent.items.isEmpty
              ? DarbEmptyState(
                  icon: Icons.history_rounded,
                  title: l10n.recentEmptyTitle,
                  body: recent.isAllowed
                      ? l10n.recentEmptyBody
                      : l10n.recentOffBody,
                )
              : DarbGroup(
                  children: [
                    for (final name in recent.items)
                      DarbRow(
                        leading: const DarbIconTile(
                          icon: Icons.history_rounded,
                        ),
                        title: name,
                        titleIsName: true,
                        onTap: () => _choose(name),
                        trailing: DarbIconButton(
                          icon: Icons.close_rounded,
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
