import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../core/services/app_logger.dart';
import 'dependencies.dart';
import 'startup.dart';
import 'theme/darb_colors.dart';

/// Prepares the process and starts DARB.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  const logger = AppLogger();
  installErrorHandlers(logger);
  LicenseRegistry.addLicense(_fontLicences);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  runApp(DarbStartup(load: () => AppDependencies.load(logger), logger: logger));
}

/// Sends every uncaught error to [logger].
void installErrorHandlers(AppLogger logger) {
  FlutterError.onError = (details) {
    // Keeps Flutter's readable console output while developing.
    if (kDebugMode) FlutterError.presentError(details);
    logger.error(
      'Uncaught framework error',
      error: details.exception,
      stackTrace: details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error('Uncaught error', error: error, stackTrace: stackTrace);
    return true;
  };
  if (kReleaseMode) {
    // A widget that fails to build leaves a quiet gap, not a grey wall of text.
    ErrorWidget.builder = (_) => ColoredBox(color: DarbColors.dark.outline);
  }
}

Stream<LicenseEntry> _fontLicences() async* {
  const fonts = {
    'Kufam': 'assets/fonts/kufam/OFL.txt',
    'Phosphor Icons': 'assets/fonts/darb_icons/LICENSE.txt',
    'Schibsted Grotesk': 'assets/fonts/schibsted_grotesk/OFL.txt',
    'Vazirmatn': 'assets/fonts/vazirmatn/OFL.txt',
  };
  for (final MapEntry(key: name, value: path) in fonts.entries) {
    yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString(path));
  }
}
