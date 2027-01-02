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

    UnderlineInputBorder border(Color color) => UnderlineInputBorder(
      borderSide: BorderSide(color: color, width: DarbSize.rule),
      borderRadius: BorderRadius.zero,
    );

    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        autofocus: autofocus,
        onSubmitted: onSubmitted,
        textInputAction: textInputAction,
        style: text.titleLarge,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: text.titleLarge!.copyWith(
            color: c.inkMuted,
            fontWeight: FontWeight.w400,
          ),
          constraints: const BoxConstraints(minHeight: DarbSize.touch),
          contentPadding: const EdgeInsets.symmetric(vertical: DarbSpace.md),
          enabledBorder: border(c.outline),
          focusedBorder: border(c.ink),
          suffixIcon: value.text.isEmpty
              ? null
              : DarbIconButton(
                  icon: Icons.close_sharp,
                  label: clearLabel,
                  onPressed: controller.clear,
                  alignment: AlignmentDirectional.centerEnd,
                ),
        ),
      ),
    );
  }
}
