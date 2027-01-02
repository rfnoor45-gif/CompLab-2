import 'package:flutter/services.dart';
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
    this.maxLength,
    this.onSubmitted,
    this.autofocus = false,
    this.textInputAction,
    super.key,
  });

  final TextEditingController controller;
  final String hint;
  final String clearLabel;

  /// Further typing is ignored beyond this many characters.
  final int? maxLength;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;

    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderSide: BorderSide(color: color, width: 1.5),
      borderRadius: const BorderRadius.all(Radius.circular(DarbRadius.md)),
    );

    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        autofocus: autofocus,
        onSubmitted: onSubmitted,
        textInputAction: textInputAction,
        inputFormatters: [
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
        ],
        style: text.titleMedium,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: text.bodyLarge!.copyWith(color: c.inkMuted),
          // A second line only when the text is set large.
          hintMaxLines: 2,
          filled: true,
          fillColor: c.surface,
          constraints: const BoxConstraints(minHeight: DarbSize.touch),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: DarbSpace.lg,
            vertical: DarbSpace.md,
          ),
          enabledBorder: border(c.outline),
          focusedBorder: border(c.ink),
          suffixIcon: value.text.isEmpty
              ? null
              : DarbIconButton(
                  icon: Icons.close_rounded,
                  label: clearLabel,
                  onPressed: controller.clear,
                ),
        ),
      ),
    );
  }
}
