import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/localization.dart';
import '../theme/darb_icons.dart';
import '../theme/darb_tokens.dart';
import 'darb_navigation.dart';

/// The frame around the four main sections: a bar below on phones, a rail at
/// the start on wide windows.
class AppShell extends StatelessWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  /// Choosing the current section again returns to its first screen.
  void _select(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isWide = MediaQuery.sizeOf(context).width >= DarbBreakpoint.rail;
    final navigation = DarbNavigation(
      axis: isWide ? Axis.vertical : Axis.horizontal,
      selected: shell.currentIndex,
      onSelected: _select,
      // In the order of the router's branches.
      destinations: [
        (
          icon: DarbIcons.mapTrifold,
          activeIcon: DarbIcons.mapTrifoldFill,
          label: l10n.navMap,
        ),
        (
          icon: DarbIcons.path,
          activeIcon: DarbIcons.pathFill,
          label: l10n.navTrip,
        ),
        (
          icon: DarbIcons.trafficCone,
          activeIcon: DarbIcons.trafficConeFill,
          label: l10n.navReports,
        ),
        (
          icon: DarbIcons.user,
          activeIcon: DarbIcons.userFill,
          label: l10n.navProfile,
        ),
      ],
    );

    // Back leads to the map first, and leaves the app only from there.
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
        body: isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  navigation,
                  Expanded(
                    // The rail already sits beside the cutout.
                    child: MediaQuery.removePadding(
                      context: context,
                      removeLeft:
                          Directionality.of(context) == TextDirection.ltr,
                      removeRight:
                          Directionality.of(context) == TextDirection.rtl,
                      child: shell,
                    ),
                  ),
                ],
              )
            : shell,
        bottomNavigationBar: isWide ? null : navigation,
      ),
    );
  }
}

/// Keeps every visited section alive. The one being opened fades in and rises a
/// few pixels into place.
class ShellBranches extends StatefulWidget {
  const ShellBranches({required this.index, required this.children, super.key});

  final int index;
  final List<Widget> children;

  @override
  State<ShellBranches> createState() => _ShellBranchesState();
}

class _ShellBranchesState extends State<ShellBranches>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void didUpdateWidget(ShellBranches oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _controller
        ..duration = context.motion(DarbMotion.standard)
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: DarbMotion.curve,
  );

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _progress,
    child: SlideTransition(
      position: Tween(
        begin: const Offset(0, 0.012),
        end: Offset.zero,
      ).animate(_progress),
      child: IndexedStack(
        index: widget.index,
        children: [
          for (final (index, child) in widget.children.indexed)
            TickerMode(enabled: index == widget.index, child: child),
        ],
      ),
    ),
  );
}
