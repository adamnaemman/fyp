import 'package:bagsense_app/main.dart';
import 'package:bagsense_app/screens/welcome_screen.dart';
import 'package:bagsense_app/services/app_prefs.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/services/permission_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:bagsense_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

AppState _state({AppPrefs? prefs}) => AppState(
      service: MockBleService(),
      permissions: FakePermissionService(),
      prefs: prefs,
    );

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Color _dot(WidgetTester tester, int i) {
  final Container c = tester.widget<Container>(find.byKey(ValueKey<String>('onboarding-dot-$i')));
  return (c.decoration! as BoxDecoration).color!;
}

Future<void> _pumpWelcome(WidgetTester tester, AppState s, {VoidCallback? onStart, VoidCallback? onSkip}) async {
  await tester.pumpWidget(MaterialApp(
    theme: buildTheme(),
    home: WelcomeScreen(
      state: s,
      onStart: onStart ?? () {},
      onSkip: onSkip ?? () {},
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('3-page slider: dot 0 active, swipe -> AI page, swipe -> permissions page, dots follow',
      (WidgetTester tester) async {
    _phone(tester);
    final AppState s = _state();
    addTearDown(s.dispose);
    await _pumpWelcome(tester, s);

    // Page 1 — How to use
    expect(find.text('HOW TO USE · 3 STEPS'), findsOneWidget);
    expect(find.text('Add item'), findsOneWidget);
    expect(_dot(tester, 0), BS.accent);
    expect(_dot(tester, 1), BS.switchOff);
    expect(_dot(tester, 2), BS.switchOff);

    // Swipe to page 2 — AI & privacy
    await tester.drag(find.byKey(const ValueKey('onboarding-pager')), const Offset(-350, 0));
    await tester.pumpAndSettle();
    expect(find.text('AI & PRIVACY'), findsOneWidget);
    expect(find.textContaining('through the BagSense proxy'), findsWidgets);
    expect(find.textContaining('Everything else stays on the phone'), findsOneWidget);
    expect(_dot(tester, 0), BS.switchOff);
    expect(_dot(tester, 1), BS.accent);
    expect(_dot(tester, 2), BS.switchOff);

    // Swipe to page 3 — Permissions
    await tester.drag(find.byKey(const ValueKey('onboarding-pager')), const Offset(-350, 0));
    await tester.pumpAndSettle();
    expect(find.text('PERMISSIONS'), findsOneWidget);
    expect(find.text('Bluetooth · Nearby devices'), findsOneWidget);
    expect(find.text('Location (GPS)'), findsOneWidget);
    expect(_dot(tester, 2), BS.accent);
    expect(_dot(tester, 0), BS.switchOff);

    // Swiping back moves the dots back
    await tester.drag(find.byKey(const ValueKey('onboarding-pager')), const Offset(350, 0));
    await tester.pumpAndSettle();
    expect(find.text('AI & PRIVACY'), findsOneWidget);
    expect(_dot(tester, 1), BS.accent);
  });

  testWidgets('NEXT on pages 1 and 2, GET STARTED on page 3, SKIP works on every page',
      (WidgetTester tester) async {
    _phone(tester);
    final AppState s = _state();
    addTearDown(s.dispose);
    int started = 0;
    int skipped = 0;
    await _pumpWelcome(tester, s, onStart: () => started++, onSkip: () => skipped++);

    // Page 1: NEXT only
    expect(find.text('NEXT'), findsOneWidget);
    expect(find.text('GET STARTED'), findsNothing);
    expect(find.text('SKIP'), findsOneWidget);
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();

    // Page 2: NEXT still, SKIP works here too
    expect(find.text('AI & PRIVACY'), findsOneWidget);
    expect(find.text('NEXT'), findsOneWidget);
    expect(find.text('GET STARTED'), findsNothing);
    await tester.tap(find.text('SKIP'));
    await tester.pumpAndSettle();
    expect(skipped, 1);
    expect(started, 0);

    // Page 3: GET STARTED
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    expect(find.text('PERMISSIONS'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);
    expect(find.text('NEXT'), findsNothing);
    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();
    expect(started, 1);
  });

  testWidgets('Bahasa Melayu strings on all 3 pages', (WidgetTester tester) async {
    _phone(tester);
    final AppState s = _state();
    addTearDown(s.dispose);
    s.setLanguage('BM');
    await _pumpWelcome(tester, s);

    expect(find.text('CARA GUNA · 3 LANGKAH'), findsOneWidget);
    expect(find.text('SETERUSNYA'), findsOneWidget);
    expect(find.text('LANGKAU'), findsOneWidget);
    await tester.tap(find.text('SETERUSNYA'));
    await tester.pumpAndSettle();
    expect(find.text('AI & PRIVASI'), findsOneWidget);
    expect(find.textContaining('proksi BagSense'), findsWidgets);
    expect(find.text('Data lain kekal dalam phone'), findsOneWidget);
    await tester.tap(find.text('SETERUSNYA'));
    await tester.pumpAndSettle();
    expect(find.text('KEBENARAN'), findsOneWidget);
    expect(find.text('Bluetooth · Peranti berdekatan'), findsOneWidget);
    expect(find.text('MULA SEKARANG'), findsOneWidget);
  });

  testWidgets('onboarding is shown only on first launch (flag persisted)', (WidgetTester tester) async {
    _phone(tester);
    final AppPrefs prefs = AppPrefs.memory();
    FakePermissionService granted() => FakePermissionService(statuses: <AppPerm, PermStatus>{
          AppPerm.location: PermStatus.granted,
        });

    // First launch: flag not set → splash, then the onboarding slider.
    final AppState first = AppState(service: MockBleService(), permissions: granted(), prefs: prefs);
    addTearDown(first.dispose);
    expect(first.onboarded, isFalse);
    expect(prefs.onboardingDone, isFalse);

    await tester.pumpWidget(BagSenseApp(state: first));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    expect(find.text('HOW TO USE · 3 STEPS'), findsOneWidget);
    expect(find.text('SCAN FOR BAGSENSE'), findsNothing);

    first.completeOnboarding();
    await tester.pumpAndSettle();
    expect(first.onboarded, isTrue);
    expect(prefs.onboardingDone, isTrue);
    expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);

    // Next launch with the same store: splash still shows, onboarding is skipped.
    final AppState second = AppState(service: MockBleService(), permissions: granted(), prefs: prefs);
    addTearDown(second.dispose);
    expect(second.onboarded, isTrue);
    await tester.pumpWidget(BagSenseApp(state: second));
    expect(find.text('HOW TO USE · 3 STEPS'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);
    expect(find.text('HOW TO USE · 3 STEPS'), findsNothing);
  });
}
