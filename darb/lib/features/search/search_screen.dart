import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';
import '../../app/theme/darb_tokens.dart';
import '../../core/utilities/text_input.dart';
import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_message.dart';
import '../../shared/widgets/darb_notice.dart';
import '../../shared/widgets/darb_page.dart';
import '../../shared/widgets/darb_row.dart';
import '../../shared/widgets/darb_text_field.dart';
import 'recent_searches_controller.dart';

/// Which end of the trip the search fills in.
enum SearchPurpose { origin, destination }

/// The search shell.
///
/// Phase 03 puts place results between the field and the recent names. Until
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
    _reportIfUnsaved(widget.recent.add(name));
    widget.onChosen(name);
  }

  Future<void> _reportIfUnsaved(Future<bool> saving) async {
    // Looked up first: this screen may be gone when saving finishes.
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.saveFailed;
    if (!await saving) showDarbMessageOn(messenger, message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isOrigin = widget.purpose == SearchPurpose.origin;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: DarbSize.pageWidth),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DarbSpace.lg,
                    DarbSpace.sm,
                    DarbSpace.lg,
                    DarbSpace.xs,
                  ),
                  child: Row(
                    children: [
                      DarbIconButton(
                        icon: Icons.arrow_back_sharp,
                        label: l10n.back,
                        onPressed: widget.onClose,
                        alignment: AlignmentDirectional.centerStart,
                      ),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            isOrigin
                                ? l10n.searchTitleOrigin
                                : l10n.searchTitleDestination,
                            style: Theme.of(context).textTheme.headlineSmall,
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
                    hint: l10n.searchHint,
                    clearLabel: l10n.searchClear,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: _choose,
                  ),
                ),
                Expanded(
                  child: ListenableBuilder(
                    listenable: Listenable.merge([_query, widget.recent]),
                    builder: (context, _) =>
                        _results(l10n, cleanTypedText(_query.text), isOrigin),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _results(AppLocalizations l10n, String typed, bool isOrigin) {
    final recent = widget.recent.items;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        DarbSpace.lg,
        DarbSpace.xl,
        DarbSpace.lg,
        DarbSpace.lg,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (typed.isNotEmpty) ...[
          DarbButton.sign(
            label: isOrigin
                ? l10n.searchUseAsOrigin(typed)
                : l10n.searchUseAsDestination(typed),
            onPressed: () => _choose(typed),
          ),
          const SizedBox(height: DarbSpace.xl),
        ],
        DarbNotice(phase: 3, body: l10n.searchPending),
        const SizedBox(height: DarbSpace.xxl),
        DarbSection(
          title: l10n.searchRecent,
          child: recent.isEmpty
              ? Text(
                  l10n.searchRecentEmpty,
                  style: Theme.of(context).textTheme.bodyMedium,
                )
              : DarbRowGroup(
                  children: [
                    for (final item in recent)
                      DarbRow(
                        title: item,
                        onTap: () => _choose(item),
                        trailing: DarbIconButton(
                          icon: Icons.close_sharp,
                          label: l10n.searchRemoveRecent(item),
                          onPressed: () =>
                              _reportIfUnsaved(widget.recent.remove(item)),
                          alignment: AlignmentDirectional.centerEnd,
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
