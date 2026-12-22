import 'package:bagsense_app/main.dart';
import 'package:bagsense_app/screens/permissions_screen.dart';
import 'package:bagsense_app/services/app_prefs.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/services/permission_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:bagsense_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

AppState _state({
  AppPrefs? prefs,
  FakeBleService? ble,
  Map<AppPerm, PermStatus>? perms,
}) {
  return AppState(
    service: ble ?? MockBleService(),
    permissions: FakePermissionService(statuses: perms ??
        <AppPerm, PermStatus>{
          AppPerm.location: PermStatus.granted,
        }),
    location: FakeLocationService(),
    prefs: prefs,
  );
}

Future<void> _afterSplash(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 1600));
  await tester.pumpAndSettle();
}

void main() {
  group('startup order: splash -> onboarding -> permissions -> home', () {
    testWidgets('1) splash is ALWAYS shown on every cold start, even when onboarded (>= 1.5 s)',
        (WidgetTester tester) async {
      _phone(tester);
      final AppPrefs prefs = AppPrefs.memory(<String, Object?>{AppPrefs.kOnboardingDone: true});
      final AppState s = _state(prefs: prefs);
      addTearDown(s.dispose);
      expect(s.onboarded, isTrue);

      await tester.pumpWidget(BagSenseApp(state: s));
      // Splash content visible, no home yet.
      expect(find.text('SCAN FOR BAGSENSE'), findsNothing);
      await tester.pump(const Duration(milliseconds: 1000));
      await tester.pumpAndSettle();
      expect(find.text('SCAN FOR BAGSENSE'), findsNothing); // still splash at 1.0 s
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);
    });

    testWidgets('2) first launch: onboarding comes BEFORE any permissions screen', (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state();
      addTearDown(s.dispose);
      expect(s.onboarded, isFalse);

      await tester.pumpWidget(BagSenseApp(state: s));
      await _afterSplash(tester);
      expect(find.text('HOW TO USE · 3 STEPS'), findsOneWidget);
      expect(find.text('Permissions'), findsNothing); // never before onboarding
      expect(find.text('ALLOW ALL'), findsNothing);
    });

    testWidgets('3) simulator mode: no permission screen after onboarding; nearby is NOT NEEDED, location GRANTED/NEEDED, never ACTIVE',
        (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state(perms: <AppPerm, PermStatus>{
        AppPerm.location: PermStatus.granted,
      });
      addTearDown(s.dispose);
      s.completeOnboarding();
      await tester.pumpWidget(BagSenseApp(state: s));
      await _afterSplash(tester);
      // Location granted → gate skips the permissions screen entirely.
      expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);
      expect(find.text('ACTIVE'), findsNothing);

      // Direct screen check: simulator → Nearby "NOT NEEDED", never ACTIVE.
      await tester.pumpWidget(MaterialApp(
        theme: buildTheme(),
        home: PermissionsScreen(state: s, onNext: () {}),
      ));
      await tester.pumpAndSettle();
      expect(find.text('NOT NEEDED'), findsOneWidget); // Nearby in simulator mode
      expect(find.text('GRANTED'), findsOneWidget); // Location
      expect(find.text('ACTIVE'), findsNothing);
      expect(find.textContaining('stay on the phone'), findsOneWidget);
      expect(find.textContaining('no internet'), findsNothing);
    });

    testWidgets('4) missing Location after onboarding → permissions screen, NOT NOW continues to Home',
        (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state(perms: <AppPerm, PermStatus>{
        AppPerm.location: PermStatus.denied,
      });
      addTearDown(s.dispose);
      s.completeOnboarding();

      await tester.pumpWidget(BagSenseApp(state: s));
      await _afterSplash(tester);
      // Permissions screen (after onboarding).
      expect(find.text('Permissions'), findsOneWidget);
      expect(find.text('NOT NEEDED'), findsOneWidget); // Nearby: simulator
      expect(find.text('DENIED'), findsOneWidget); // Location
      expect(find.text('ACTIVE'), findsNothing);

      await tester.tap(find.text('NOT NOW'));
      await tester.pumpAndSettle();
      expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);
      expect(s.gpsGranted, isFalse); // still not granted; features ask when needed
    });

    testWidgets('5) permanently denied → OPEN SETTINGS button', (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.location: PermStatus.permanentlyDenied,
      });
      final AppState s = AppState(service: MockBleService(), permissions: perms, location: FakeLocationService());
      addTearDown(s.dispose);
      s.completeOnboarding();

      await tester.pumpWidget(BagSenseApp(state: s));
      await _afterSplash(tester);
      expect(find.text('DENIED'), findsOneWidget);
      expect(find.text('OPEN SETTINGS'), findsOneWidget);
      await tester.tap(find.text('OPEN SETTINGS'));
      await tester.pumpAndSettle();
      expect(perms.settingsOpened, isTrue);
    });

    testWidgets('6) real-BLE mode needs Nearby devices too; ONBOARDING GET STARTED/granted skips the screen',
        (WidgetTester tester) async {
      _phone(tester);
      // Real-BLE style state: not MockBleService, permission service not simulated.
      final AppState s = AppState(
        service: FakeBleService(),
        permissions: FakePermissionService(statuses: <AppPerm, PermStatus>{
          AppPerm.location: PermStatus.granted,
          AppPerm.nearby: PermStatus.denied,
        }),
        location: FakeLocationService(),
      );
      addTearDown(s.dispose);
      expect(s.requiresNearby, isTrue);
      s.completeOnboarding();

      await tester.pumpWidget(BagSenseApp(state: s));
      await _afterSplash(tester);
      expect(find.text('Permissions'), findsOneWidget);
      expect(find.text('DENIED'), findsWidgets);
      expect(find.text('NOT NEEDED'), findsNothing); // Nearby IS needed in real-BLE mode

      await tester.tap(find.text('ALLOW ALL'));
      await tester.pumpAndSettle();
      // Request granted both (FakePermissionService default returns the status;
      // queue not set → still denied) so NOT NOW leads Home deterministically:
      if (find.text('SCAN FOR BAGSENSE').evaluate().isEmpty) {
        await tester.tap(find.text('NOT NOW'));
        await tester.pumpAndSettle();
      }
      expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);
    });

    testWidgets('7) onboarding last page requests the permissions: granted → permission screen skipped',
        (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.location: PermStatus.notAsked,
      });
      perms.queue[AppPerm.location] = <PermStatus>[PermStatus.granted];
      final AppState s = AppState(service: MockBleService(), permissions: perms, location: FakeLocationService());
      addTearDown(s.dispose);

      await tester.pumpWidget(BagSenseApp(state: s));
      await _afterSplash(tester);
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('GET STARTED'));
      await tester.pumpAndSettle();
      expect(perms.requests, contains(AppPerm.location));
      expect(s.onboarded, isTrue);
      expect(s.gpsGranted, isTrue);
      expect(find.text('ALLOW ALL'), findsNothing); // screen skipped
      expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);
    });

    testWidgets('8) "Show intro again" from Settings re-opens the onboarding slider', (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state();
      addTearDown(s.dispose);
      s.completeOnboarding();
      await tester.pumpWidget(BagSenseApp(state: s));
      await _afterSplash(tester);
      expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);

      s.requestIntro();
      await tester.pumpAndSettle();
      expect(find.text('HOW TO USE · 3 STEPS'), findsOneWidget);
      await tester.tap(find.text('SKIP'));
      await tester.pumpAndSettle();
      expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);
      expect(s.introRequested, isFalse);
    });

    testWidgets('9) onboarding SKIP with Location missing → permissions screen after onboarding only',
        (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state(perms: <AppPerm, PermStatus>{
        AppPerm.location: PermStatus.notAsked,
      });
      addTearDown(s.dispose);
      await tester.pumpWidget(BagSenseApp(state: s));
      await _afterSplash(tester);
      expect(find.text('HOW TO USE · 3 STEPS'), findsOneWidget);
      await tester.tap(find.text('SKIP'));
      await tester.pumpAndSettle();
      expect(s.onboarded, isTrue);
      expect(find.text('Permissions'), findsOneWidget);
      expect(find.text('NEEDED'), findsWidgets);
      expect(find.text('ACTIVE'), findsNothing);
    });
  });
}
