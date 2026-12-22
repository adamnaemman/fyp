import 'dart:convert';

import 'package:bagsense_app/main.dart';
import 'package:bagsense_app/models/inventory_round.dart';
import 'package:bagsense_app/models/item.dart';
import 'package:bagsense_app/screens/last_seen_screen.dart';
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

InventoryRound _round(AppState s, {required bool keys, required bool charger, required DateTime at}) {
  final Map<String, bool> present = <String, bool>{
    'Wallet': s.itemByName('Wallet')?.present ?? false,
    'Keys': keys,
    'Phone': true,
    'Water bottle': true,
    'Notebook': s.itemByName('Notebook')?.present ?? false,
    'Charger': charger,
  };
  final Map<String, int?> rssi = <String, int?>{'Wallet': -41, 'Keys': -58, 'Phone': -62, 'Water bottle': -66, 'Notebook': null, 'Charger': -72};
  return InventoryRound(
    timestamp: at,
    items: <Item>[
      for (final Item i in s.items)
        Item(
          id: i.id,
          name: i.name,
          epc: i.epc,
          pocket: i.pocket,
          present: present[i.name] ?? i.present,
          category: i.category,
          lastRssi: (present[i.name] ?? false) ? rssi[i.name] : null,
          lastSeen: at,
        ),
    ],
  );
}

AppState _fake(
  FakeBleService ble, {
  FakeNotificationService? notif,
  Map<AppPerm, PermStatus>? perms,
  Future<bool> Function(Uri)? urlOpener,
}) {
  return AppState(
    service: ble,
    permissions: FakePermissionService(statuses: perms ?? <AppPerm, PermStatus>{
      AppPerm.nearby: PermStatus.granted,
      AppPerm.location: PermStatus.granted,
    }),
    location: FakeLocationService(),
    notifications: notif,
    urlOpener: urlOpener,
  );
}

void main() {
  group('Missing-item notification', () {
    test('fires once when a required item goes missing after a scan; silent when alerts are off', () async {
      final FakeBleService ble = FakeBleService();
      final FakeNotificationService notif = FakeNotificationService();
      final AppState s = _fake(ble, notif: notif);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      await s.connectBag();

      final DateTime t0 = DateTime(2026, 12, 22, 10, 0);
      ble.script.add(_round(s, keys: false, charger: true, at: t0));
      await s.requestScan();
      expect(notif.shown.length, 1);
      expect(notif.shown.first['title'], 'Item missing after the scan');
      expect(notif.shown.first['body'], contains('Keys'));
      expect(notif.shown.first['body'], startsWith('1 missing'));

      // Alerts off → no notification, even when another item goes missing.
      s.setLeftBehindAlert(false);
      ble.script.add(_round(s, keys: false, charger: false, at: t0.add(const Duration(minutes: 1))));
      await s.requestScan();
      expect(notif.shown.length, 1);
      expect(s.missingItems.map((Item i) => i.name).toSet(), contains('Charger'));
    });
  });

  group('Google Maps', () {
    testWidgets('OPEN IN GOOGLE MAPS launches the external map app with the checkpoint coordinates',
        (WidgetTester tester) async {
      _phone(tester);
      final List<Uri> opened = <Uri>[];
      final AppState s = _fake(
        FakeBleService(),
        urlOpener: (Uri uri) async {
          opened.add(uri);
          return true;
        },
      );
      addTearDown(s.dispose);
      await s.refreshPermissions();
      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: LastSeenScreen(state: s, itemName: 'Wallet')));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, -900));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OPEN IN GOOGLE MAPS'));
      await tester.pumpAndSettle();

      expect(opened.length, 1);
      expect(opened.first.toString(), contains('google.com/maps/search'));
      expect(opened.first.toString(), contains('3.25264'));
      expect(opened.first.toString(), contains('101.73728'));
    });

    testWidgets('last-seen unavailable state is shown when location was denied at checkpoint time',
        (WidgetTester tester) async {
      _phone(tester);
      final FakeBleService ble = FakeBleService();
      final AppState s = _fake(ble, perms: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.granted,
        AppPerm.location: PermStatus.denied,
      });
      addTearDown(s.dispose);
      await s.refreshPermissions();
      await s.connectBag();
      ble.script.add(_round(s, keys: false, charger: true, at: DateTime(2026, 12, 22, 10, 0)));
      await s.requestScan();
      expect(s.lastSeenFor('Keys'), isNull);
      expect(s.locationUnavailable, isTrue);

      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: LastSeenScreen(state: s, itemName: 'Keys')));
      await tester.pumpAndSettle();
      expect(find.text('Location unavailable'), findsOneWidget);
      expect(
        find.text('Location permission was denied or there was no GPS fix when the checkpoint was saved.'),
        findsOneWidget,
      );
    });
  });

  group('Settings', () {
    testWidgets('shows mode switch, alerts, demo scenarios, export, privacy, delete; BLE contract moved to Diagnostics',
        (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _fake(FakeBleService());
      addTearDown(s.dispose);
      s.completeOnboarding();
      await s.refreshPermissions();
      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: BagSenseApp(state: s)));
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings_rounded));
      await tester.pumpAndSettle();

      expect(find.text('APP MODE'), findsOneWidget);
      expect(find.text('MISSING-ITEM ALERTS'), findsOneWidget);
      expect(find.text('DEMO SCENARIOS'), findsOneWidget);
      expect(find.text('EXPORT DATA'), findsOneWidget);

      await tester.drag(find.byType(ListView).first, const Offset(0, -700));
      await tester.pumpAndSettle();
      expect(find.text('PRIVACY'), findsOneWidget);
      expect(find.text('MY DATA'), findsOneWidget);
      expect(find.text('DIAGNOSTICS'), findsOneWidget);
      expect(find.textContaining('stored on this phone only'), findsOneWidget);
      // BLE UUIDs no longer on the Settings root.
      expect(find.textContaining('6b1d0001'), findsNothing);

      await tester.ensureVisible(find.text('DIAGNOSTICS'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DIAGNOSTICS'));
      await tester.pumpAndSettle();
      expect(find.textContaining('6b1d0001'), findsOneWidget);
      expect(find.textContaining('Bateri beg'), findsNothing); // diagnostics uses its own label
      expect(find.text('78% · simulated'), findsOneWidget);
    });

    testWidgets('mode switch, demo scenarios, export strings and delete my data work', (WidgetTester tester) async {
      _phone(tester);
      // MockBleService = simulator mode.
      final AppState s = AppState(
        service: MockBleService(),
        permissions: FakePermissionService(statuses: <AppPerm, PermStatus>{
          AppPerm.location: PermStatus.granted,
        }),
        location: FakeLocationService(),
      );
      addTearDown(s.dispose);
      s.completeOnboarding();
      await s.refreshPermissions();
      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: BagSenseApp(state: s)));
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.settings_rounded));
      await tester.pumpAndSettle();

      // Mode switch: simulator (default) → real device → back.
      expect(s.isSimulatorMode, isTrue);
      await tester.tap(find.byType(BSSwitch).first);
      await tester.pumpAndSettle();
      expect(s.isSimulatorMode, isFalse);
      await tester.tap(find.byType(BSSwitch).first);
      await tester.pumpAndSettle();
      expect(s.isSimulatorMode, isTrue);

      // Demo scenarios
      await tester.tap(find.text('All present (6/6)'));
      await tester.pumpAndSettle();
      expect(s.presentCount, 6);
      await tester.tap(find.text('2 missing (4/6)'));
      await tester.pumpAndSettle();
      expect(s.presentCount, 4);
      await tester.tap(find.text('Foreign tag'));
      await tester.pumpAndSettle();
      expect(s.hasForeignTag, isTrue);

      // Export data (CSV + JSON strings)
      final String csv = s.exportCsv();
      expect(csv.split('\n').first, 'id,name,epc,pocket,category,present,last_rssi,last_seen');
      expect(csv, contains('Wallet'));
      final Map<String, dynamic> json = jsonDecode(s.exportJson()) as Map<String, dynamic>;
      expect((json['items'] as List<dynamic>).length, 6);
      expect((json['lists'] as List<dynamic>).length, 3);
      expect(json['lastSeen'], isA<Map<String, dynamic>>());

      // Delete my data
      await tester.drag(find.byType(ListView).first, const Offset(0, -1400));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DELETE MY DATA'));
      await tester.pumpAndSettle();
      expect(find.text('Delete all data?'), findsOneWidget);
      await tester.tap(find.text('DELETE'));
      await tester.pumpAndSettle();
      expect(s.totalCount, 0);
      expect(s.lists, isEmpty);
      expect(s.log, isEmpty);
      expect(s.lastSeenFor('Wallet'), isNull);
    });

    testWidgets('connected Beg tab shows the battery clearly labelled as simulated', (WidgetTester tester) async {
      _phone(tester);
      final FakeBleService ble = FakeBleService();
      final AppState s = _fake(ble);
      addTearDown(s.dispose);
      s.completeOnboarding();
      await s.refreshPermissions();
      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: BagSenseApp(state: s)));
      await tester.pump(const Duration(milliseconds: 1600));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      await tester.tap(find.text('SCAN FOR BAGSENSE'));
      await tester.pumpAndSettle();
      expect(find.text('Bag battery 78% · simulated'), findsOneWidget);
      expect(find.text('ACTIVE LIST'), findsOneWidget);
    });
  });

  testWidgets('Wi-Fi sync screen is gone from the app', (WidgetTester tester) async {
    _phone(tester);
    final AppState s = _fake(FakeBleService());
    addTearDown(s.dispose);
    s.completeOnboarding();
    await s.refreshPermissions();
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: BagSenseApp(state: s)));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.textContaining('Wi-Fi'), findsNothing);
    expect(find.textContaining('Sync Wi-Fi'), findsNothing);
  });
}
