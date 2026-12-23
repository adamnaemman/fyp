import 'package:bagsense_app/main.dart';
import 'package:bagsense_app/models/inventory_round.dart';
import 'package:bagsense_app/models/item.dart';
import 'package:bagsense_app/models/scan_reading.dart';
import 'package:bagsense_app/screens/loading_screen.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/services/permission_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:bagsense_app/theme.dart';
import 'package:bagsense_app/widgets/nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _advance(WidgetTester tester, int ms) async {
  int left = ms;
  while (left > 0) {
    const int step = 50;
    await tester.pump(const Duration(milliseconds: step));
    left -= step;
  }
}

AppState _mockState() {
  final AppState s = AppState(
    service: MockBleService(),
    // Location granted so the startup gate lands on Home (simulator mode
    // never needs Nearby devices).
    permissions: SimulatedPermissionService(initial: <AppPerm, PermStatus>{
      AppPerm.location: PermStatus.granted,
    }),
  );
  s.completeOnboarding();
  return s;
}

AppState _fakeState(FakeBleService ble) {
  final AppState s = AppState(
    service: ble,
    permissions: FakePermissionService(statuses: <AppPerm, PermStatus>{
      AppPerm.nearby: PermStatus.granted,
      AppPerm.location: PermStatus.granted,
    }),
    location: FakeLocationService(),
  );
  s.completeOnboarding();
  return s;
}

int _activeTab(WidgetTester tester) => tester.widget<BottomNav>(find.byType(BottomNav).last).active;

Future<void> _pop(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tabs: Beg = connect + checklist; Cari hub; pushed screens keep the right tab highlighted',
      (WidgetTester tester) async {
    _phone(tester);
    final AppState s = _mockState();
    addTearDown(s.dispose);
    await tester.pumpWidget(BagSenseApp(state: s));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    // Tab 1 (Beg) when disconnected: connection prompt (checklist appears once connected)
    expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);
    expect(find.text('4 of 6 present'), findsNothing);

    // Tab 3 (Cari): hub with the four entries
    await tester.tap(find.byIcon(Icons.location_on_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Find in bag'), findsOneWidget);
    expect(find.text('Pocket map'), findsOneWidget);
    expect(find.text('Last location'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);

    // Pocket map pushed from the hub keeps Cari highlighted (active == 2)
    await tester.tap(find.text('Pocket map').first);
    await tester.pumpAndSettle();
    expect(find.text('Pocket map'), findsWidgets);
    expect(_activeTab(tester), 2);
    await _pop(tester);

    // History too
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(_activeTab(tester), 2);
    expect(find.text('History'), findsWidgets);
    await _pop(tester);

    // Settings tab (4) and Lists tab (2)
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
    await tester.tap(find.byIcon(Icons.check_box_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Lists'), findsWidgets);
  });

  testWidgets('connected state: bag name, Scan now, Disconnect, list switcher; Scan for bag only when disconnected',
      (WidgetTester tester) async {
    _phone(tester);
    final AppState s = _mockState();
    addTearDown(s.dispose);
    await tester.pumpWidget(BagSenseApp(state: s));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);
    expect(find.text('SCAN NOW'), findsNothing);

    await tester.tap(find.text('SCAN FOR BAGSENSE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await _advance(tester, 2000);
    await tester.pumpAndSettle();
    expect(s.isConnected, isTrue);
    expect(find.text('SCAN FOR BAGSENSE'), findsNothing);
    expect(find.text('BagSense-68CC'), findsWidgets);
    expect(find.text('SCAN NOW'), findsOneWidget);
    expect(find.text('DISCONNECT'), findsOneWidget);
    expect(find.text('ACTIVE LIST'), findsOneWidget);
    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Morning class'), findsOneWidget);
    expect(find.text('Trip'), findsOneWidget);

    // List switcher changes which items the checklist counts
    await tester.tap(find.text('Morning class'));
    await tester.pumpAndSettle();
    expect(s.activeList!.id, 'class');
    expect(find.text('3 of 4 present'), findsOneWidget);
    expect(find.text('Wallet'), findsNothing); // Wallet is in Daily, not in Morning class
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    expect(find.text('4 of 6 present'), findsOneWidget);

    // Disconnect returns to the Scan for bag state
    await tester.tap(find.text('DISCONNECT'));
    await tester.pumpAndSettle();
    expect(s.isConnected, isFalse);
    expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);
    expect(find.text('SCAN NOW'), findsNothing);
  });

  testWidgets('end-to-end: connect -> scan -> missing (several) -> last seen -> Cari last seen',
      (WidgetTester tester) async {
    _phone(tester);
    final AppState s = _mockState();
    addTearDown(s.dispose);
    await tester.pumpWidget(BagSenseApp(state: s));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    // connect
    await tester.tap(find.text('SCAN FOR BAGSENSE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Searching for bag'), findsOneWidget);
    await _advance(tester, 2000);
    await tester.pumpAndSettle();

    // scan (Loading 6 -> Missing 3)
    await tester.tap(find.text('SCAN NOW'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Scanning bag…'), findsOneWidget);
    await _advance(tester, 1600);
    await tester.pumpAndSettle();
    expect(find.text('Missing item'), findsWidgets);
    expect(find.text('WALLET'), findsOneWidget);
    expect(find.text('1 other items missing'), findsOneWidget);
    expect(_activeTab(tester), 0);

    // GPS card -> 2f Last location (seed checkpoint, KICT)
    expect(find.textContaining('KICT'), findsWidgets);
    await tester.tap(find.text('LAST SEEN · GPS'));
    await tester.pumpAndSettle();
    expect(find.text('Last location'), findsOneWidget);
    expect(find.textContaining('KICT'), findsWidgets);
    // Last location belongs to Cari, so the highlighted tab is Cari (2) even when
    // opened from the Missing item screen.
    expect(_activeTab(tester), 2);

    // Cari -> Last location list -> Wallet row -> item detail -> Last location
    await tester.tap(find.byIcon(Icons.location_on_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Last location'));
    await tester.pumpAndSettle();
    expect(find.text('Wallet'), findsWidgets);
    expect(_activeTab(tester), 2);
    await tester.tap(find.text('Wallet').last);
    await tester.pumpAndSettle();
    expect(find.text('Item details'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OPEN LAST LOCATION'));
    await tester.pumpAndSettle();
    expect(find.text('Last location'), findsWidgets);
    expect(_activeTab(tester), 2);
  });

  testWidgets('scan timeout: no answer in 6 s shows the timeout state; TRY AGAIN succeeds', (WidgetTester tester) async {
    _phone(tester);
    final FakeBleService ble = FakeBleService();
    final AppState s = _fakeState(ble);
    addTearDown(s.dispose);
    await s.connectBag();
    expect(s.isConnected, isTrue);

    await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: LoadingScreen(state: s)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Scanning bag…'), findsOneWidget);

    // No round arrives: after the 6 s app timeout the screen shows the timeout state.
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('The bag did not answer'), findsOneWidget);
    expect(find.text('TRY AGAIN'), findsOneWidget);

    // Add a round that changes the checklist (Wallet missing, all others present) and retry.
    final DateTime at = DateTime(2026, 12, 22, 10, 0);
    ble.script.add(InventoryRound(timestamp: at, items: <Item>[
      const Item(id: '1', name: 'Wallet', epc: 'e1', pocket: 'A', present: false),
      const Item(id: '2', name: 'Keys', epc: 'e2', pocket: 'A', present: true, lastRssi: -58),
      const Item(id: '3', name: 'Phone', epc: 'e3', pocket: 'B', present: true, lastRssi: -62),
      const Item(id: '4', name: 'Water bottle', epc: 'e4', pocket: 'B', present: true, lastRssi: -66),
      const Item(id: '5', name: 'Notebook', epc: 'e5', pocket: 'C', present: true, lastRssi: -70),
      const Item(id: '6', name: 'Charger', epc: 'e6', pocket: 'C', present: true, lastRssi: -72),
    ]));
    await tester.tap(find.text('TRY AGAIN'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text('WALLET'), findsOneWidget);
    expect(s.presentCount, 5);
  });

  testWidgets('foreign tag flow: unknown EPC in a round -> 5d -> register or ignore', (WidgetTester tester) async {
    _phone(tester);
    final DateTime at = DateTime(2026, 12, 22, 10, 5);
    final FakeBleService ble = FakeBleService(rounds: <InventoryRound>[
      InventoryRound(
        timestamp: at,
        readings: <ScanReading>[
          ScanReading(epc: 'E2806A9600005027E7A2D891', rssi: -55, present: true, at: at),
          ScanReading(epc: 'E2806A9600009027FFFF0099', rssi: -58, present: true, at: at), // unknown
        ],
        items: <Item>[
          const Item(id: '1', name: 'Wallet', epc: 'E280 6A96 0000 5027 E7A2 D891', pocket: 'A', present: true, lastRssi: -55),
          const Item(id: '2', name: 'Keys', epc: 'E280 6A96 0000 4027 E7A2 D091', pocket: 'A', present: true, lastRssi: -58),
          const Item(id: '3', name: 'Phone', epc: 'E280 6A96 0000 5027 E7A2 D491', pocket: 'B', present: true, lastRssi: -62),
          const Item(id: '4', name: 'Water bottle', epc: 'E280 6A96 0000 5027 E7A2 CC91', pocket: 'B', present: true, lastRssi: -66),
          const Item(id: '5', name: 'Notebook', epc: 'E280 6A96 0000 4027 E7A2 DC91', pocket: 'C', present: true, lastRssi: -70),
          const Item(id: '6', name: 'Charger', epc: 'E280 6A96 0000 8027 FFFF 0009', pocket: 'C', present: true, lastRssi: -72),
        ],
      ),
    ]);
    final AppState s = _fakeState(ble);
    addTearDown(s.dispose);
    await s.connectBag();

    // 1) ignore
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: LoadingScreen(state: s)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text('Foreign tag'), findsOneWidget);
    expect(find.text('E2806A9600009027FFFF0099'), findsOneWidget); // detected EPC shown
    await tester.tap(find.text('IGNORE THIS TAG'));
    await tester.pumpAndSettle();
    expect(s.hasForeignTag, isFalse);

    // 2) register: the Beg checklist shows the banner and leads to 5d -> Register tag
    s.applyScenario('foreign_tag');
    expect(s.hasForeignTag, isTrue);
    await tester.pumpWidget(BagSenseApp(state: s));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Foreign tag detected during the scan'), findsOneWidget);
    await tester.tap(find.text('REVIEW FOREIGN TAG'));
    await tester.pumpAndSettle();
    expect(find.text('Foreign tag'), findsOneWidget);
    await tester.tap(find.text('REGISTER AS ITEM'));
    await tester.pumpAndSettle();
    expect(find.text('Register tag'), findsOneWidget);
  });

  testWidgets('scan result with all items present pops back to the Beg tab checklist', (WidgetTester tester) async {
    _phone(tester);
    final DateTime at = DateTime(2026, 12, 22, 10, 10);
    final FakeBleService ble = FakeBleService(rounds: <InventoryRound>[
      InventoryRound(timestamp: at, items: <Item>[
        const Item(id: '1', name: 'Wallet', epc: 'e1', pocket: 'A', present: true, lastRssi: -41),
        const Item(id: '2', name: 'Keys', epc: 'e2', pocket: 'A', present: true, lastRssi: -58),
        const Item(id: '3', name: 'Phone', epc: 'e3', pocket: 'B', present: true, lastRssi: -62),
        const Item(id: '4', name: 'Water bottle', epc: 'e4', pocket: 'B', present: true, lastRssi: -66),
        const Item(id: '5', name: 'Notebook', epc: 'e5', pocket: 'C', present: true, lastRssi: -70),
        const Item(id: '6', name: 'Charger', epc: 'e6', pocket: 'C', present: true, lastRssi: -72),
      ]),
    ]);
    final AppState s = _fakeState(ble);
    addTearDown(s.dispose);
    await s.refreshPermissions();
    await tester.pumpWidget(BagSenseApp(state: s));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    await tester.tap(find.text('SCAN FOR BAGSENSE'));
    await tester.pumpAndSettle();
    expect(s.isConnected, isTrue);
    await tester.tap(find.text('SCAN NOW'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(find.text('Missing item'), findsNothing);
    expect(find.text('6 of 6 present'), findsOneWidget);
    expect(find.text('Scan now'), findsNothing); // still the Beg tab (scan now is uppercase)
    expect(find.text('SCAN NOW'), findsOneWidget);
  });
}
