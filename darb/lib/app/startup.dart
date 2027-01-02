import 'package:material_ui/material_ui.dart';

import '../core/errors/app_exception.dart';
import '../core/services/app_logger.dart';
import '../shared/widgets/darb_button.dart';
import '../shared/widgets/darb_loading.dart';
import 'app.dart';
import 'dependencies.dart';
import 'localization/localization.dart';
import 'theme/darb_theme.dart';
import 'theme/darb_tokens.dart';

/// Loads what the app needs, then shows it. Shows the loading mark meanwhile,
/// and a way to try again when loading fails.
class DarbStartup extends StatefulWidget {
  const DarbStartup({required this.load, required this.logger, super.key});

  final Future<AppDependencies> Function() load;
  final AppLogger logger;

  @override
  State<DarbStartup> createState() => _DarbStartupState();
}

class _DarbStartupState extends State<DarbStartup> {
  AppDependencies? _dependencies;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final dependencies = await widget.load();
      if (mounted) setState(() => _dependencies = dependencies);
    } on Object catch (error, stackTrace) {
      widget.logger.error(
        'Startup failed',
        error: error,
        stackTrace: stackTrace,
      );
      if (mounted) setState(() => _error = error);
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final dependencies = _dependencies;
    if (dependencies != null) return DarbApp(dependencies: dependencies);

    // Settings are not available yet, so this follows the device.
    return SystemLocaleBuilder(
      builder: (context, locale) {
        ThemeData theme(Brightness brightness) => DarbTheme.build(
          brightness: brightness,
          languageCode: locale.languageCode,
        );
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: theme(Brightness.light),
          darkTheme: theme(Brightness.dark),
          // No `home`: a navigator here would overwrite the link the app was
          // opened with before the router could read it.
          builder: (context, _) => SystemBars(
            child: Scaffold(
              body: Center(
                child: _error == null
                    ? const DarbLoading(size: 112)
                    : _StartupError(error: _error!, onRetry: _retry),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final error = this.error;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DarbSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.startupErrorTitle, style: text.headlineMedium),
              const SizedBox(height: DarbSpace.sm),
              Text(switch (error) {
                ConfigurationException() => l10n.startupErrorConfiguration,
                StorageException() => l10n.startupErrorStorage,
                _ => l10n.startupErrorUnknown,
              }, style: text.bodyLarge),
              // A wrong build stays wrong: trying again would not help.
              if (error is! ConfigurationException) ...[
                const SizedBox(height: DarbSpace.xl),
                DarbButton.primary(label: l10n.retry, onPressed: onRetry),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
