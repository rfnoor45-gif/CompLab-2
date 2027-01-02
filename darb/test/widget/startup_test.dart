import 'dart:async';

import 'package:darb/app/dependencies.dart';
import 'package:darb/app/startup.dart';
import 'package:darb/core/errors/app_exception.dart';
import 'package:darb/features/home/home_screen.dart';
import 'package:darb/shared/widgets/darb_loading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

void main() {
  Future<void> start(
    WidgetTester tester,
    Future<AppDependencies> Function() load,
  ) async {
    tester
      ..useWindow(phone)
      ..useDeviceLocales(const [Locale('en')]);
    await tester.pumpWidget(
      DarbStartup(load: load, logger: LogRecorder().logger),
    );
  }

  testWidgets('shows the loading mark, then the app', (tester) async {
    final loading = Completer<AppDependencies>();
    await start(tester, () => loading.future);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(DarbLoading), findsOneWidget);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);

    loading.complete(testDependencies());
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('explains a storage failure and can try again', (tester) async {
    var attempts = 0;
    await start(tester, () async {
      if (attempts++ == 0) throw const StorageException('unreadable');
      return testDependencies();
    });
    await tester.pumpAndSettle();
    expect(find.text("DARB couldn't start"), findsOneWidget);
    expect(find.textContaining('Saved settings'), findsOneWidget);

    await tester.tapText('Try again');
    expect(attempts, 2);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('does not offer to retry a wrongly configured build', (
    tester,
  ) async {
    await start(tester, () async => throw const ConfigurationException('env'));
    await tester.pumpAndSettle();
    expect(find.textContaining('set up incorrectly'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('the loading mark stands still with reduced motion', (
    tester,
  ) async {
    tester.useReducedMotion();
    await start(tester, () => Completer<AppDependencies>().future);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });
}
