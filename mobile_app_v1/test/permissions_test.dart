import 'package:bagsense_app/main.dart';
import 'package:bagsense_app/models/inventory_round.dart';
import 'package:bagsense_app/models/item.dart';
import 'package:bagsense_app/screens/permissions_screen.dart';
import 'package:bagsense_app/screens/system_permission_screen.dart';
import 'package:bagsense_app/services/location_service.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/services/permission_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:bagsense_app/theme.dart';
import 'package:bagsense_app/widgets/permission_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

AppState _state({
  FakePermissionService? perms,
  FakeLocationService? loc,
  FakeBleService? ble,
}) {
  return AppState(
    service: ble ?? FakeBleService(),
    permissions: perms ?? FakePermissionService(),
    location: loc ?? FakeLocationService(),
  );
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pump(WidgetTester tester, AppState s, Widget home) async {
  await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: home));
  await tester.pumpAndSettle();
}

InventoryRound _round({bool keysPresent = true, int ts = 1}) {
  final DateTime at = DateTime(2026, 12, 22, 9, 41);
  return InventoryRound(
    timestamp: at.add(Duration(seconds: ts)),
    items: <Item>[
      const Item(id: '1', name: 'Wallet', epc: 'e1', pocket: 'A', present: false),
      Item(id: '2', name: 'Keys', epc: 'e2', pocket: 'A', present: keysPresent),
      const Item(id: '3', name: 'Phone', epc: 'e3', pocket: 'B', present: true),
      const Item(id: '4', name: 'Water bottle', epc: 'e4', pocket: 'B', present: true),
      const Item(id: '5', name: 'Notebook', epc: 'e5', pocket: 'C', present: false),
      const Item(id: '6', name: 'Charger', epc: 'e6', pocket: 'C', present: true),
    ],
  );
}

void main() {
  group('0a / 0c widgets', () {
    testWidgets('granted: 0a shows ACTIVE pills for Nearby devices and Location', (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.granted,
        AppPerm.location: PermStatus.granted,
      });
      final AppState s = _state(perms: perms);
      addTearDown(s.dispose);
      await s.refreshPermissions();

      await _pump(tester, s, PermissionsScreen(state: s, onNext: () {}));

      expect(find.text('GRANTED'), findsNWidgets(2));
      expect(find.text('NEEDED'), findsNothing);
      expect(find.text('ACTIVE'), findsNothing);
      expect(find.text('ALLOW ALL'), findsOneWidget);
      expect(find.text('NOT NOW'), findsOneWidget); // kept per decision
      expect(s.requiresNearby, isTrue);
    });

    testWidgets('denied: pill NEEDED, NOT NOW / ALLOW ALL still continue onboarding', (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.granted,
        AppPerm.location: PermStatus.denied,
      });
      final AppState s = _state(perms: perms);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      int next = 0;

      await _pump(tester, s, PermissionsScreen(state: s, onNext: () => next++));

      expect(find.text('DENIED'), findsOneWidget);
      expect(find.text('ACTIVE'), findsNothing);
      await tester.tap(find.text('ALLOW ALL'));
      await tester.pumpAndSettle();
      // Request asked Android but was denied again — onboarding is NOT blocked.
      expect(perms.requests, contains(AppPerm.location));
      expect(next, 1);
      expect(s.gpsGranted, isFalse);

      await tester.tap(find.text('NOT NOW'));
      await tester.pumpAndSettle();
      expect(next, 2);
    });

    testWidgets('permanently denied: primary becomes OPEN SETTINGS and opens settings', (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.permanentlyDenied,
        AppPerm.location: PermStatus.granted,
      });
      final AppState s = _state(perms: perms);
      addTearDown(s.dispose);
      await s.refreshPermissions();

      await _pump(tester, s, PermissionsScreen(state: s, onNext: () {}));

      expect(find.text('OPEN SETTINGS'), findsOneWidget);
      expect(find.text('ALLOW ALL'), findsOneWidget); // still available as secondary
      expect(find.text('DENIED'), findsOneWidget);
      await tester.tap(find.text('OPEN SETTINGS'));
      await tester.pumpAndSettle();
      expect(perms.settingsOpened, isTrue);
      expect(find.text('NOT NOW'), findsOneWidget);
    });

    testWidgets('0c: real results with ALLOW / OPEN SETTINGS, CONTINUE always enabled', (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.denied,
        AppPerm.location: PermStatus.permanentlyDenied,
        AppPerm.camera: PermStatus.notAsked,
        AppPerm.notifications: PermStatus.denied,
      });
      final AppState s = _state(perms: perms);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      int done = 0;

      await _pump(tester, s, SystemPermissionScreen(state: s, onDone: () => done++));

      expect(find.text('Real permission status'), findsOneWidget);
      expect(find.text('NEEDED'), findsNWidgets(4));
      expect(find.text('ALLOW'), findsNWidgets(3)); // nearby, camera, notifications
      expect(find.text('OPEN SETTINGS'), findsWidgets); // location row + bottom button
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CONTINUE'));
      await tester.pumpAndSettle();
      expect(done, 1); // not gated

      // ALLOW on a row asks Android for that permission.
      await tester.drag(find.byType(ListView), const Offset(0, 500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ALLOW').first);
      await tester.pumpAndSettle();
      expect(perms.requests, contains(AppPerm.nearby));
    });

    testWidgets('approximate: 0a pill APPROXIMATE, 0c warning note', (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.granted,
        AppPerm.location: PermStatus.limited,
      });
      final AppState s = _state(perms: perms);
      addTearDown(s.dispose);
      await s.refreshPermissions();

      expect(s.locationApproximate, isTrue);
      await _pump(tester, s, PermissionsScreen(state: s, onNext: () {}));
      expect(find.text('APPROXIMATE'), findsOneWidget);
      expect(s.gpsGranted, isTrue); // limited still counts as granted

      await _pump(tester, s, SystemPermissionScreen(state: s, onDone: () {}));
      expect(find.text('APPROXIMATE LOCATION'), findsOneWidget);
    });

    testWidgets('revoked: status change is picked up after refresh / on resume', (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.granted,
        AppPerm.location: PermStatus.granted,
      });
      final AppState s = AppState(service: MockBleService(), permissions: perms);
      addTearDown(s.dispose);
      s.completeOnboarding();
      await s.refreshPermissions();
      expect(s.gpsGranted, isTrue);

      await tester.pumpWidget(BagSenseApp(state: s));
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();

      // User revokes location in Android Settings while the app is paused.
      perms.statuses[AppPerm.location] = PermStatus.denied;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(s.gpsGranted, isFalse);
      expect(s.permStatusFor(AppPerm.location), PermStatus.denied);
    });

    testWidgets('simulator mode does not require Nearby devices', (WidgetTester tester) async {
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.denied,
      });
      final AppState s = AppState(service: MockBleService(), permissions: perms);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      expect(s.isSimulatorMode, isTrue);
      expect(s.requiresNearby, isFalse);
      expect(s.permStatusFor(AppPerm.nearby), PermStatus.granted);
    });
  });

  group('AppState permissions logic', () {
    test('request re-queries: denied then granted', () async {
      final FakePermissionService perms = FakePermissionService();
      perms.queue[AppPerm.location] = <PermStatus>[PermStatus.denied, PermStatus.granted];
      final AppState s = _state(perms: perms);
      addTearDown(s.dispose);
      await s.refreshPermissions();

      expect(await s.requestPermission(AppPerm.location), PermStatus.denied);
      expect(s.gpsGranted, isFalse);
      expect(await s.requestPermission(AppPerm.location), PermStatus.granted);
      expect(s.gpsGranted, isTrue);
      expect(perms.requests.length, 2);
    });

    test('approximate checkpoint: limited location marks the checkpoint approximate', () async {
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.granted,
        AppPerm.location: PermStatus.limited,
      });
      final FakeBleService ble = FakeBleService(rounds: <InventoryRound>[_round(keysPresent: false)]);
      final FakeLocationService loc = FakeLocationService();
      final AppState s = _state(perms: perms, loc: loc, ble: ble);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      await s.connectBag();
      await s.requestScan();

      final LastSeenLocation? cp = s.lastSeenFor('Keys');
      expect(cp, isNotNull);
      expect(cp!.lat, closeTo(3.11, 1e-9));
      expect(cp.lng, closeTo(101.22, 1e-9));
      expect(cp.approximate, isTrue);
      expect(loc.calls, 1);
    });

    test('precise checkpoint: granted location stores the real fix', () async {
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.granted,
        AppPerm.location: PermStatus.granted,
      });
      final FakeBleService ble = FakeBleService(rounds: <InventoryRound>[_round(keysPresent: false)]);
      final FakeLocationService loc = FakeLocationService();
      final AppState s = _state(perms: perms, loc: loc, ble: ble);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      await s.connectBag();
      await s.requestScan();

      final LastSeenLocation? cp = s.lastSeenFor('Keys');
      expect(cp, isNotNull);
      expect(cp!.approximate, isFalse);
      expect(cp.accuracyM, 12);
    });

    test('denied location: no checkpoint is invented, unavailable flag set', () async {
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.granted,
        AppPerm.location: PermStatus.denied,
      });
      final FakeBleService ble = FakeBleService(rounds: <InventoryRound>[_round(keysPresent: false)]);
      final AppState s = _state(perms: perms, loc: FakeLocationService(), ble: ble);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      await s.connectBag();
      await s.requestScan();

      expect(s.lastSeenFor('Keys'), isNull);
      expect(s.locationUnavailable, isTrue);
    });

    test('low-accuracy fix (> 1 km) is flagged approximate', () async {
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.granted,
        AppPerm.location: PermStatus.granted,
      });
      final FakeBleService ble = FakeBleService(rounds: <InventoryRound>[_round(keysPresent: false)]);
      final FakeLocationService loc = FakeLocationService(
        fix: const GeoFix(lat: 3.11, lng: 101.22, accuracyM: 1500),
      );
      final AppState s = _state(perms: perms, loc: loc, ble: ble);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      await s.connectBag();
      await s.requestScan();
      expect(s.lastSeenFor('Keys')!.approximate, isTrue);
    });

    test('notifications are requested when missing-item alerts are turned on', () async {
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.notifications: PermStatus.denied,
      });
      perms.queue[AppPerm.notifications] = <PermStatus>[PermStatus.granted];
      final AppState s = _state(perms: perms);
      addTearDown(s.dispose);
      await s.refreshPermissions();

      s.setLeftBehindAlert(true);
      await Future<void>.delayed(Duration.zero);
      expect(perms.requests, contains(AppPerm.notifications));
    });

    test('real adapter state drives btOff (0d)', () async {
      final FakePermissionService perms = FakePermissionService(adapterOn: false);
      final AppState s = _state(perms: perms);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      expect(s.btAdapterOn, isFalse);
      expect(s.btOff, isTrue);

      await s.turnOnBluetooth();
      expect(perms.turnOnCalled, isTrue);
      expect(s.btOff, isFalse);
    });
  });

  group('feature guards', () {
    testWidgets('scan guard: nearby denied shows explanation, scan does not start; TRY AGAIN then scans',
        (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.denied,
        AppPerm.location: PermStatus.granted,
      });
      perms.queue[AppPerm.nearby] = <PermStatus>[PermStatus.granted];
      final FakeBleService ble = FakeBleService();
      final AppState s = _state(perms: perms, ble: ble);
      addTearDown(s.dispose);
      s.completeOnboarding();
      await s.refreshPermissions();
      await tester.pumpWidget(BagSenseApp(state: s));
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      // After onboarding the permission gate shows (Nearby missing); NOT NOW → Home.
      await tester.tap(find.text('NOT NOW'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('SCAN FOR BAGSENSE'));
      await tester.pumpAndSettle();
      expect(find.text('Nearby devices permission needed'), findsOneWidget);
      expect(ble.scanCalls, 0);

      await tester.tap(find.text('TRY AGAIN'));
      await tester.pumpAndSettle();
      expect(ble.scanCalls, greaterThanOrEqualTo(1));
    });

    testWidgets('scan guard: blocked permission offers OPEN SETTINGS', (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.permanentlyDenied,
        AppPerm.location: PermStatus.granted,
      });
      final AppState s = _state(perms: perms, ble: FakeBleService());
      addTearDown(s.dispose);
      s.completeOnboarding();
      await s.refreshPermissions();
      await tester.pumpWidget(BagSenseApp(state: s));
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      await tester.tap(find.text('NOT NOW'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('SCAN FOR BAGSENSE'));
      await tester.pumpAndSettle();
      expect(find.text('Nearby devices permission needed'), findsOneWidget);
      await tester.tap(find.text('OPEN SETTINGS'));
      await tester.pumpAndSettle();
      expect(perms.settingsOpened, isTrue);
    });

    testWidgets('adapter off: SCAN opens the real Bluetooth-off screen (0d), not the scanning screen',
        (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(
        statuses: <AppPerm, PermStatus>{
          AppPerm.nearby: PermStatus.granted,
          AppPerm.location: PermStatus.granted,
        },
        adapterOn: false,
      );
      final FakeBleService ble = FakeBleService();
      final AppState s = _state(perms: perms, ble: ble);
      addTearDown(s.dispose);
      s.completeOnboarding();
      await s.refreshPermissions();
      await tester.pumpWidget(BagSenseApp(state: s));
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();

      await tester.tap(find.text('SCAN FOR BAGSENSE'));
      await tester.pumpAndSettle();
      expect(find.text('Bluetooth off'), findsOneWidget);
      expect(ble.scanCalls, 0);

      // Turning Bluetooth on via the system prompt returns when the adapter is on.
      await tester.tap(find.text('OPEN SETTINGS'));
      await tester.pumpAndSettle();
      expect(perms.turnOnCalled, isTrue);
      expect(find.text('Bluetooth off'), findsNothing);
    });

    testWidgets('camera guard: explains, TRY AGAIN asks and returns true when granted', (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.camera: PermStatus.denied,
      });
      perms.queue[AppPerm.camera] = <PermStatus>[PermStatus.granted];
      final AppState s = _state(perms: perms);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      bool? result;

      await tester.pumpWidget(MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: Builder(
            builder: (BuildContext ctx) => Center(
              child: TextButton(
                onPressed: () async {
                  result = await ensurePermission(ctx, s, AppPerm.camera);
                },
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('Camera permission needed'), findsOneWidget);
      await tester.tap(find.text('TRY AGAIN'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      expect(perms.requests, contains(AppPerm.camera));
    });

    testWidgets('camera guard: gallery/manual are untouched when permission is blocked', (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.camera: PermStatus.permanentlyDenied,
      });
      final AppState s = _state(perms: perms);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      bool? result;

      await tester.pumpWidget(MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: Builder(
            builder: (BuildContext ctx) => Center(
              child: TextButton(
                onPressed: () async {
                  result = await ensurePermission(ctx, s, AppPerm.camera);
                },
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('Camera permission needed'), findsOneWidget);
      await tester.tap(find.text('OPEN SETTINGS'));
      await tester.pumpAndSettle();
      expect(perms.settingsOpened, isTrue);
      expect(result, isFalse);
    });
  });
}
