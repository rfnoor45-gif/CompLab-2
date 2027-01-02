import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_tokens.dart';
import 'darb_folio.dart';

/// Says plainly that part of DARB is still being built, and which phase brings
/// it.
class DarbNotice extends StatelessWidget {
  const DarbNotice({
    required this.phase,
    required this.body,
    this.title,
    super.key,
  });

  final int phase;
  final String? title;

  /// Names the phase in words as well.
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: DarbSpace.xs),
          child: DarbFolio(phase: phase, height: 44),
        ),
        const SizedBox(width: DarbSpace.lg),
        Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) Text(title!, style: text.titleSmall),
                Text(body, style: text.bodyMedium),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
