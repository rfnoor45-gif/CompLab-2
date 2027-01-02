import 'package:material_ui/material_ui.dart';

import '../../app/theme/darb_colors.dart';
import '../../app/theme/darb_tokens.dart';
import 'darb_surface.dart';

enum _Kind { primary, secondary, quiet }

/// Text buttons. Use at most one [DarbButton.primary] per screen: it is the one
/// red surface, and it marks the way forward.
class DarbButton extends StatelessWidget {
  const DarbButton.primary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
    this.spokenLabel,
    super.key,
  }) : _kind = _Kind.primary;

  /// Any other action.
  const DarbButton.secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
    this.spokenLabel,
    super.key,
  }) : _kind = _Kind.secondary;

  /// An action that should not draw attention, such as cancel or clear.
  const DarbButton.quiet({
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
    this.spokenLabel,
    super.key,
  }) : _kind = _Kind.quiet;

  final String label;

  /// For screen readers, when a short [label] relies on what is around it.
  final String? spokenLabel;
  final IconData? icon;

  /// Slightly lower, for a button that shares a line with text.
  final bool compact;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final _Kind _kind;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final (background, foreground) = switch (_kind) {
      _Kind.primary => (c.accent, c.onAccent),
      _Kind.secondary => (c.field, c.ink),
      _Kind.quiet => (Colors.transparent, c.ink),
    };

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(64, compact ? DarbSize.touchCompact : DarbSize.touch),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: compact ? DarbSpace.lg : DarbSpace.xl,
          vertical: DarbSpace.sm,
        ),
      ),
      textStyle: WidgetStatePropertyAll(
        compact ? text.titleSmall : text.labelLarge,
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(DarbRadius.md)),
        ),
      ),
      elevation: const WidgetStatePropertyAll(0),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      animationDuration: DarbMotion.quick,
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) && _kind != _Kind.quiet
            ? c.field
            : background,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? c.inkMuted : foreground,
      ),
      overlayColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.focused)
            ? foreground.withValues(alpha: 0.12)
            : states.contains(WidgetState.hovered)
            ? foreground.withValues(alpha: 0.06)
            : null,
      ),
    );

    return DarbPressable(
      enabled: onPressed != null,
      child: TextButton(
        onPressed: onPressed,
        style: style,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: DarbSize.iconSmall),
              const SizedBox(width: DarbSpace.sm),
            ],
            Flexible(
              child: Text(
                label,
                semanticsLabel: spokenLabel,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An icon-only button. [label] is its tooltip and its spoken name.
class DarbIconButton extends StatelessWidget {
  const DarbIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.filled = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Gives the button a fill of its own, for one that stands alone.
  final bool filled;

  @override
  Widget build(BuildContext context) => DarbPressable(
    enabled: onPressed != null,
    child: IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Icon(icon),
      color: context.colors.ink,
      disabledColor: context.colors.outline,
      constraints: const BoxConstraints.tightFor(
        width: DarbSize.touchCompact,
        height: DarbSize.touchCompact,
      ),
      style: ButtonStyle(
        backgroundColor: filled
            ? WidgetStatePropertyAll(context.colors.field)
            : null,
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(DarbRadius.md)),
          ),
        ),
      ),
    ),
  );
}

typedef DarbMapControl = ({
  IconData icon,
  String label,
  VoidCallback onPressed,
});

/// Controls that float over the map, joined where they belong together.
class DarbMapControls extends StatelessWidget {
  const DarbMapControls({
    required this.controls,
    this.axis = Axis.vertical,
    super.key,
  });

  final List<DarbMapControl> controls;
  final Axis axis;

  @override
  Widget build(BuildContext context) => DarbSurface(
    elevation: DarbElevation.floating,
    radius: DarbRadius.md,
    child: Flex(
      direction: axis,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final control in controls)
          DarbIconButton(
            icon: control.icon,
            label: control.label,
            onPressed: control.onPressed,
          ),
      ],
    ),
  );
}
