import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'dependencies.dart';
import 'localization/localization.dart';
import 'router/app_router.dart';
import 'theme/darb_theme.dart';
import 'theme/darb_tokens.dart';

/// The running application, once everything it needs has loaded.
class DarbApp extends StatefulWidget {
  const DarbApp({required this.dependencies, this.initialLocation, super.key});

  final AppDependencies dependencies;
  final String? initialLocation;

  @override
  State<DarbApp> createState() => _DarbAppState();
}

class _DarbAppState extends State<DarbApp> {
  late final GoRouter _router = createRouter(
    widget.dependencies,
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.dependencies.settings;
    return SystemLocaleBuilder(
      builder: (context, systemLocale) => ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final locale = settings.language.locale ?? systemLocale;
          ThemeData theme(Brightness brightness) => DarbTheme.build(
            brightness: brightness,
            languageCode: locale.languageCode,
          );
          return MaterialApp.router(
            routerConfig: _router,
            onGenerateTitle: (context) => context.l10n.appName,
            debugShowCheckedModeBanner: false,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            themeMode: settings.themeMode,
            theme: theme(Brightness.light),
            darkTheme: theme(Brightness.dark),
            themeAnimationDuration: DarbMotion.standard,
            builder: (context, child) => SystemBars(child: child!),
          );
        },
      ),
    );
  }
}

/// Keeps the system bar icons legible on screens without an app bar.
class SystemBars extends StatelessWidget {
  const SystemBars({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: DarbTheme.systemOverlay(Theme.of(context).brightness),
    child: child,
  );
}

/// Rebuilds when the device language changes while DARB is open.
class SystemLocaleBuilder extends StatefulWidget {
  const SystemLocaleBuilder({required this.builder, super.key});

  final Widget Function(BuildContext context, Locale locale) builder;

  @override
  State<SystemLocaleBuilder> createState() => _SystemLocaleBuilderState();
}

class _SystemLocaleBuilderState extends State<SystemLocaleBuilder>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) => setState(() {});

  @override
  Widget build(BuildContext context) => widget.builder(
    context,
    resolveSystemLocale(WidgetsBinding.instance.platformDispatcher.locales),
  );
}
