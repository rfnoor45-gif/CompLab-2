import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/darb_button.dart';
import '../../shared/widgets/darb_page.dart';
import '../localization/localization.dart';
import '../theme/darb_tokens.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({required this.onGoToMap, super.key});

  final VoidCallback onGoToMap;

  @override
  Widget build(BuildContext context) => DarbPage(
    title: context.l10n.notFoundTitle,
    children: [
      Text(
        context.l10n.notFoundBody,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      const SizedBox(height: DarbSpace.xl),
      DarbButton.primary(
        label: context.l10n.notFoundAction,
        onPressed: onGoToMap,
      ),
    ],
  );
}
