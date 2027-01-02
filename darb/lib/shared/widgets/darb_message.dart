import 'package:material_ui/material_ui.dart';

import '../../app/localization/localization.dart';

/// Shows a short message at the bottom of the screen, replacing any previous
/// one. Takes the messenger and not a context, because messages usually follow
/// asynchronous work and the calling screen may be gone by then.
void showDarbMessageOn(ScaffoldMessengerState messenger, String message) {
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Tells the person when [saving] completes with false.
Future<void> reportIfUnsaved(BuildContext context, Future<bool> saving) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = context.l10n.saveFailed;
  if (!await saving) showDarbMessageOn(messenger, message);
}
