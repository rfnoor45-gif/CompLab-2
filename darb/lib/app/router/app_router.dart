import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';
import '../../features/navigation/trip_screen.dart';
import '../../features/profile/design_gallery_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/reports/reports_screen.dart';
import '../../features/search/search_screen.dart';
import '../dependencies.dart';
import '../shell/app_shell.dart';
import '../theme/darb_tokens.dart';
import 'not_found_screen.dart';

abstract final class AppRoutes {
  static const String map = '/map';
  static const String trip = '/trip';
  static const String reports = '/reports';
  static const String profile = '/profile';
  static const String gallery = '/profile/design-system';
  static const String search = '/search';

  static String searchFor(SearchPurpose purpose) =>
      '$search?for=${purpose.name}';
}

/// A page that fades in while rising slightly, for search: it opens from the
/// screen it belongs to and returns to it.
Page<void> _risingPage(
  BuildContext context, {
  required LocalKey key,
  required Widget child,
}) => CustomTransitionPage<void>(
  key: key,
  transitionDuration: context.motion(DarbMotion.standard),
  reverseTransitionDuration: context.motion(DarbMotion.quick),
  child: child,
  transitionsBuilder: (context, animation, _, child) {
    final progress = CurvedAnimation(
      parent: animation,
      curve: DarbMotion.curve,
      reverseCurve: Curves.easeIn,
    );
    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(progress),
        child: child,
      ),
    );
  },
);

/// Call once and keep the result: the router owns the navigation state.
GoRouter createRouter(AppDependencies app, {String? initialLocation}) {
  final rootKey = GlobalKey<NavigatorState>();

  Widget search(BuildContext context, GoRouterState state) {
    final purpose =
        SearchPurpose.values.asNameMap()[state.uri.queryParameters['for']] ??
        SearchPurpose.destination;

    // Opened from a link there is nothing below to return to.
    void close() =>
        context.canPop() ? context.pop() : context.go(AppRoutes.map);

    return SearchScreen(
      purpose: purpose,
      recent: app.recentSearches,
      onClose: close,
      onChosen: (name) {
        switch (purpose) {
          case SearchPurpose.origin:
            app.trip.setOrigin(name);
          case SearchPurpose.destination:
            app.trip.setDestination(name);
        }
        close();
      },
    );
  }

  void openSearch(BuildContext context, SearchPurpose purpose) =>
      context.push<void>(AppRoutes.searchFor(purpose));

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation ?? AppRoutes.map,
    errorBuilder: (context, state) =>
        NotFoundScreen(onGoToMap: () => context.go(AppRoutes.map)),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.map),
      GoRoute(
        path: AppRoutes.search,
        parentNavigatorKey: rootKey,
        pageBuilder: (context, state) => _risingPage(
          context,
          key: state.pageKey,
          child: search(context, state),
        ),
      ),
      StatefulShellRoute(
        builder: (context, state, shell) => AppShell(shell: shell),
        navigatorContainerBuilder: (context, shell, children) =>
            ShellBranches(index: shell.currentIndex, children: children),
        // In the order of AppShell's destinations.
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.map,
                builder: (context, _) => HomeScreen(
                  map: app.map,
                  trip: app.trip,
                  recent: app.recentSearches,
                  settings: app.settings,
                  onSearch: () =>
                      openSearch(context, SearchPurpose.destination),
                  onPickOrigin: () => openSearch(context, SearchPurpose.origin),
                  onOpenTrip: () => context.go(AppRoutes.trip),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.trip,
                builder: (context, _) => TripScreen(
                  trip: app.trip,
                  recent: app.recentSearches,
                  onPickOrigin: () => openSearch(context, SearchPurpose.origin),
                  onPickDestination: () =>
                      openSearch(context, SearchPurpose.destination),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.reports,
                builder: (_, _) => const ReportsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, _) => ProfileScreen(
                  config: app.config,
                  settings: app.settings,
                  recent: app.recentSearches,
                  onOpenGallery: () => context.go(AppRoutes.gallery),
                ),
                routes: [
                  if (app.config.showsDeveloperTools)
                    GoRoute(
                      path: 'design-system',
                      builder: (context, _) => DesignGalleryScreen(
                        onBack: () => context.go(AppRoutes.profile),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
