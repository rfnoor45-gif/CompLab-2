import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import 'darb_button.dart';

/// Single-line text input with a clear button while it holds text.
class DarbTextField extends StatelessWidget {
  const DarbTextField({
    required this.controller,
    required this.hint,
    required this.clearLabel,
    this.onSubmitted,
    this.autofocus = false,
    this.textInputAction,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final String clearLabel;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderSide: BorderSide(color: color, width: width),
          borderRadius: const BorderRadius.all(
            Radius.circular(DarbRadius.control),
          ),
        );

    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        autofocus: autofocus,
        onSubmitted: onSubmitted,
        textInputAction: textInputAction,
        style: text.bodyLarge,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: text.bodyLarge!.copyWith(color: c.inkMuted),
          filled: true,
          fillColor: c.surface,
          constraints: const BoxConstraints(minHeight: DarbSize.touch),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: DarbSpace.lg,
            vertical: DarbSpace.md,
          ),
          enabledBorder: border(c.outline),
          focusedBorder: border(c.ink, 2),
          suffixIcon: value.text.isEmpty
              ? null
              : DarbIconButton(
                  icon: Icons.close_sharp,
                  label: clearLabel,
                  onPressed: controller.clear,
                ),
        ),
      ),
    );
  }
}
