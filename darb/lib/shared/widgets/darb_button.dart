import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import 'direction_sign_border.dart';

enum _Kind { sign, outlined, quiet }

/// Text buttons. Use at most one [DarbButton.sign] per screen: it marks the way
/// forward, and two signs would point in two directions.
class DarbButton extends StatelessWidget {
  /// The primary action, shaped like a direction sign.
  const DarbButton.sign({
    required this.label,
    required this.onPressed,
    super.key,
  }) : _kind = _Kind.sign,
       icon = null;

  /// A secondary action.
  const DarbButton.outlined({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  }) : _kind = _Kind.outlined;

  /// A tertiary action, such as cancel or clear.
  const DarbButton.quiet({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  }) : _kind = _Kind.quiet;

  final String label;
  final IconData? icon;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final _Kind _kind;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme.labelLarge!;
    final child = icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: DarbSize.iconSmall),
              const SizedBox(width: DarbSpace.sm),
              Flexible(child: Text(label)),
            ],
          );

    const rectangle = RoundedRectangleBorder();

    ButtonStyle style({
      required Color? background,
      required Color foreground,
      required OutlinedBorder shape,
      BorderSide? side,
      EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
        horizontal: DarbSpace.lg,
        vertical: DarbSpace.md,
      ),
    }) => ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(64, DarbSize.touch)),
      padding: WidgetStatePropertyAll(padding),
      // Labels start where all other text starts.
      alignment: AlignmentDirectional.centerStart,
      textStyle: WidgetStatePropertyAll(text),
      shape: WidgetStatePropertyAll(shape),
      side: WidgetStatePropertyAll(side),
      elevation: const WidgetStatePropertyAll(0),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      animationDuration: DarbMotion.quick,
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) && background != null
            ? c.tint
            : background ?? Colors.transparent,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? c.inkMuted : foreground,
      ),
      overlayColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.focused)
            ? foreground.withValues(alpha: 0.16)
            : states.contains(WidgetState.hovered)
            ? foreground.withValues(alpha: 0.08)
            : null,
      ),
    );

    return switch (_kind) {
      _Kind.sign => FilledButton(
        onPressed: onPressed,
        style: style(
          background: c.accent,
          foreground: c.onAccent,
          shape: const DirectionSignBorder(),
          padding: EdgeInsetsDirectional.fromSTEB(
            DarbSpace.lg,
            DarbSpace.md,
            DarbSpace.lg + DirectionSignBorder.pointFor(DarbSize.touch),
            DarbSpace.md,
          ),
        ),
        child: child,
      ),
      _Kind.outlined => OutlinedButton(
        onPressed: onPressed,
        style: style(
          background: null,
          foreground: c.ink,
          shape: rectangle,
          side: BorderSide(color: c.ink),
        ),
        child: child,
      ),
      _Kind.quiet => TextButton(
        onPressed: onPressed,
        style: style(background: null, foreground: c.ink, shape: rectangle),
        child: child,
      ),
    };
  }
}

/// A square icon-only button. [label] is its tooltip and its spoken name.
class DarbIconButton extends StatelessWidget {
  const DarbIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.alignment = Alignment.center,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Where the icon sits in its touch area. At a page margin, put it on that
  /// side so that it lines up with the text.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: label,
    icon: Icon(icon),
    alignment: alignment,
    padding: EdgeInsets.zero,
    color: context.colors.ink,
    disabledColor: context.colors.outline,
    constraints: const BoxConstraints.tightFor(
      width: DarbSize.touch,
      height: DarbSize.touch,
    ),
    style: const ButtonStyle(
      shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
    ),
  );
}
