import 'package:bagsense_app/l10n.dart';
import 'package:bagsense_app/screens/checkpoints_screen.dart';
import 'package:bagsense_app/screens/find_hub_screen.dart';
import 'package:bagsense_app/screens/find_item_detail_screen.dart';
import 'package:bagsense_app/screens/history_screen.dart';
import 'package:bagsense_app/screens/last_seen_screen.dart';
import 'package:bagsense_app/screens/pocket_map_screen.dart';
import 'package:bagsense_app/screens/search_tab.dart';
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

AppState _state({FakeBleService? ble, Map<AppPerm, PermStatus>? perms}) {
  return AppState(
    service: ble ?? FakeBleService(),
    clock: () => DateTime(2026, 12, 23, 10, 0),
    permissions: FakePermissionService(
      statuses: perms ??
          <AppPerm, PermStatus>{
            AppPerm.nearby: PermStatus.granted,
            AppPerm.location: PermStatus.granted,
          },
    ),
    location: FakeLocationService(),
  );
}

Future<void> _show(WidgetTester tester, Widget screen) async {
  _phone(tester);
  await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: screen));
  await tester.pumpAndSettle();
}

void _pop(WidgetTester tester) {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
}

void main() {
  testWidgets('Find in bag: missing items show no dBm and say when they were last seen',
      (WidgetTester tester) async {
    final AppState s = _state();
    addTearDown(s.dispose);
    await _show(tester, BgScaffold(child: SearchTab(state: s)));

    // Same latest scan as the Bag tab: 4 of 6 detected, Wallet + Notebook missing.
    expect(s.presentCount, 4);
    expect(s.missingItems.map((i) => i.name).toSet(), <String>{'Wallet', 'Notebook'});

    // Strongest signal is the strongest DETECTED tag, never the missing Wallet.
    expect(find.text('STRONGEST SIGNAL · KEYS'), findsOneWidget);
    expect(find.text('-58 dBm'), findsWidgets);
    expect(find.text('-41 dBm'), findsNothing);

    // The two missing rows have no reading: '—' + missing pill + last seen time.
    expect(find.text('missing'), findsNWidgets(2));
    expect(find.text('Last seen 08:12'), findsNWidgets(2));
    expect(find.text('—'), findsNWidgets(2));

    // Signal wording: measured by the reader inside the bag, rough guide only.
    expect(find.textContaining('measured by the UHF reader inside the bag'), findsOneWidget);
    expect(find.textContaining('move slowly towards the pocket'), findsNothing);
    expect(find.textContaining('move the phone towards the pocket'), findsNothing);
  });

  testWidgets('missing item is missing with the same last seen time on every Find screen',
      (WidgetTester tester) async {
    final AppState s = _state();
    addTearDown(s.dispose);
    final DateTime seenAt = s.itemByName('Wallet')!.lastSeen!;
    expect(L.clock(seenAt), '08:12');
    expect(s.lastSeenFor('Wallet'), isNotNull);

    // Pocket map
    await _show(tester, PocketMapScreen(state: s));
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.text('Last seen 08:12'), findsNWidgets(2));
    expect(find.text('missing'), findsNWidgets(2));
    expect(find.text('UPDATE TAG LOCATION'), findsNothing); // generic button removed

    // Last location list
    await _show(tester, CheckpointsScreen(state: s));
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.textContaining('Last seen 08:12'), findsWidgets);

    // Last location screen
    await _show(tester, LastSeenScreen(state: s, itemName: 'Wallet'));
    expect(find.text('Last location'), findsOneWidget);
    expect(find.text('08:12'), findsOneWidget); // big last-seen clock
    expect(find.text('missing'), findsOneWidget);
    expect(find.text('UPDATE LOCATION'), findsNothing);
    expect(find.text('Change location'), findsNothing);

    // Item detail (opened by tapping any item)
    await _show(tester, FindItemDetailScreen(state: s, itemName: 'Wallet'));
    expect(find.text('Item details'), findsOneWidget);
    expect(find.text('missing'), findsOneWidget);
    expect(find.textContaining('Last seen 08:12'), findsOneWidget);
    expect(find.text('—'), findsOneWidget); // no dBm for a missing item
  });

  testWidgets('Find home summary: missing count + names + last scan, all detected, never scanned',
      (WidgetTester tester) async {
    final AppState s = _state();
    addTearDown(s.dispose);
    await _show(tester, BgScaffold(child: FindHubScreen(state: s)));

    expect(find.text('FIND STATUS'), findsOneWidget);
    expect(find.text('2 items missing'), findsOneWidget);
    expect(find.text('Wallet, Notebook'), findsOneWidget);
    expect(find.text('Last scan 09:41'), findsOneWidget);
    expect(find.text('Bag not connected'), findsOneWidget);

    // Nothing missing
    s.applyScenario('all_present');
    await tester.pumpAndSettle();
    expect(find.text('All items detected'), findsOneWidget);
    expect(find.text('2 items missing'), findsNothing);
    expect(find.text('Wallet, Notebook'), findsNothing);

    // Never scanned
    s.deleteAllData();
    await tester.pumpAndSettle();
    expect(find.text('Never scanned'), findsOneWidget);
    expect(find.text('No saved scan yet'), findsOneWidget);
  });

  testWidgets('Find screens show the scanning state while a scan is in flight', (WidgetTester tester) async {
    final FakeBleService ble = FakeBleService();
    final AppState s = _state(ble: ble);
    addTearDown(s.dispose);
    await s.connectBag();
    final Future<void> scanning = s.requestScan();
    await tester.pump();
    expect(s.inventoryBusy, isTrue);

    _phone(tester);
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: BgScaffold(child: SearchTab(state: s))));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Scanning bag…'), findsOneWidget);

    await tester.pump(const Duration(seconds: 7)); // requestScan timeout
    await scanning;
    await tester.pump(const Duration(milliseconds: 50));
    expect(s.inventoryBusy, isFalse);
    expect(find.text('Scanning bag…'), findsNothing);
  });

  testWidgets('Find in bag states: not connected notice, Scan again stays on the screen',
      (WidgetTester tester) async {
    final AppState s = _state();
    addTearDown(s.dispose);
    await _show(tester, BgScaffold(child: SearchTab(state: s)));
    expect(find.text('Bag not connected'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SCAN AGAIN'));
    await tester.pump();
    expect(find.text('Bag not connected. Connect in the Bag tab first.'), findsOneWidget);
    expect(find.text('Pocket map'), findsNothing); // stayed on Find in bag

    // Never scanned
    s.deleteAllData();
    await tester.pumpAndSettle();
    expect(find.text('Never scanned'), findsOneWidget);
    expect(find.text('No bag scan yet. Connect to the bag and tap SCAN AGAIN.'), findsOneWidget);
  });

  testWidgets('pocket map: moving an item changes only that item; missing rows open detail',
      (WidgetTester tester) async {
    final AppState s = _state();
    addTearDown(s.dispose);
    await _show(tester, PocketMapScreen(state: s));

    await tester.tap(find.text('Keys'));
    await tester.pumpAndSettle();
    expect(find.text('Change location'), findsOneWidget);
    expect(find.text('Keys · choose a new pocket'), findsOneWidget);

    await tester.tap(find.text('Pocket B · Front'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SAVE LOCATION'));
    await tester.pumpAndSettle();

    // Only Keys moved.
    expect(find.text('Pocket map'), findsWidgets);
    expect(s.itemByName('Keys')!.pocket, 'B');
    expect(s.itemByName('Wallet')!.pocket, 'A');
    expect(s.itemByName('Notebook')!.pocket, 'C');
    expect(s.itemByName('Phone')!.pocket, 'B');
    expect(s.itemByName('Water bottle')!.pocket, 'B');
    expect(s.itemByName('Charger')!.pocket, 'C');
    expect(s.itemsInPocket('A').map((i) => i.name).toList(), <String>['Wallet']);
    expect(s.itemsInPocket('B').map((i) => i.name).toList(), <String>['Keys', 'Phone', 'Water bottle']);
    expect(s.pocketHistoryFor('Keys').first.pocket, 'B');
    expect(s.log.first.type, LogType.pocket);
    expect(s.log.first.itemName, 'Keys');

    // A missing item cannot be moved: tapping it opens the item detail.
    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    expect(find.text('Item details'), findsOneWidget);
    expect(find.text('Change location'), findsNothing);
  });

  testWidgets('item detail: actions fit the status (missing has no move pocket)',
      (WidgetTester tester) async {
    final AppState s = _state();
    addTearDown(s.dispose);

    // Present item: signal, pocket, move pocket. No checkpoint -> no location.
    await _show(tester, FindItemDetailScreen(state: s, itemName: 'Keys'));
    expect(find.text('-58 dBm'), findsOneWidget);
    expect(find.text('present'), findsOneWidget);
    expect(find.text('No location recorded for this item.'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('MOVE POCKET'), findsOneWidget);
    expect(find.text('OPEN LAST LOCATION'), findsNothing);

    // Missing item: no dBm, last location + history, NO move pocket.
    await _show(tester, FindItemDetailScreen(state: s, itemName: 'Wallet'));
    expect(find.text('-41 dBm'), findsNothing);
    expect(find.text('—'), findsOneWidget);
    expect(find.textContaining('3.25264'), findsOneWidget);
    expect(find.textContaining('± 15 m'), findsOneWidget);
    expect(find.text('RECENT HISTORY · 2'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.text('MOVE POCKET'), findsNothing);
    expect(find.text('OPEN LAST LOCATION'), findsOneWidget);
  });

  testWidgets('last location: saved coordinates + accuracy, Maps + Scan again, never the pocket picker',
      (WidgetTester tester) async {
    final AppState s = _state();
    addTearDown(s.dispose);
    await _show(tester, LastSeenScreen(state: s, itemName: 'Wallet'));

    // Real saved coordinates + accuracy (shared checkpoint), not a fake map.
    expect(find.text('Latitude'), findsOneWidget);
    expect(find.text('3.25264'), findsOneWidget);
    expect(find.text('Longitude'), findsOneWidget);
    expect(find.text('101.73728'), findsOneWidget);
    expect(find.text('± 15 m'), findsOneWidget);

    // No hard-coded distance / reason rows any more.
    expect(find.textContaining('km from you'), findsNothing);
    expect(find.textContaining('Tag missing'), findsNothing);

    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('OPEN IN GOOGLE MAPS'), findsOneWidget);
    expect(find.text('SCAN AGAIN'), findsOneWidget);
    expect(find.text('UPDATE LOCATION'), findsNothing);
    expect(find.text('Change location'), findsNothing);
  });

  testWidgets('last location: no location recorded + permission off states', (WidgetTester tester) async {
    final AppState s = _state();
    addTearDown(s.dispose);
    await _show(tester, LastSeenScreen(state: s, itemName: 'Keys'));
    expect(find.text('No location recorded'), findsOneWidget);
    expect(find.text('OPEN IN GOOGLE MAPS'), findsOneWidget); // disabled, not hidden

    final AppState denied = _state(perms: <AppPerm, PermStatus>{
      AppPerm.nearby: PermStatus.granted,
      AppPerm.location: PermStatus.denied,
    });
    addTearDown(denied.dispose);
    await denied.refreshPermissions();
    await _show(tester, LastSeenScreen(state: denied, itemName: 'Keys'));
    expect(find.text('Location permission is off'), findsOneWidget);
    expect(find.text('Location permission is off — no new location will be recorded.'), findsOneWidget);
  });

  testWidgets('history: filters work and tapping a row opens that item', (WidgetTester tester) async {
    final AppState s = _state();
    addTearDown(s.dispose);
    await _show(tester, HistoryScreen(state: s));

    expect(find.text('Last location (GPS)'), findsWidgets);
    await tester.tap(find.text('Last location (GPS)').first);
    await tester.pumpAndSettle();
    expect(find.text('Item details'), findsOneWidget);
    expect(find.text('Wallet'), findsWidgets);
    _pop(tester);
    await tester.pumpAndSettle();

    // Scan filter: only scan rows.
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('Scan · zip closed'), findsWidgets);
    expect(find.text('Last location (GPS)'), findsNothing);
    expect(find.text('Tag registered'), findsNothing);

    // Tag filter: only tag rows.
    await tester.tap(find.text('Tag'));
    await tester.pumpAndSettle();
    expect(find.text('Tag registered'), findsWidgets);
    expect(find.text('Scan · zip closed'), findsNothing);

    // Location filter: missing + pocket rows.
    await tester.tap(find.text('Location'));
    await tester.pumpAndSettle();
    expect(find.text('Last location (GPS)'), findsWidgets);
    expect(find.text('Tag registered'), findsNothing);
  });

  testWidgets('shared status: a new scan updates every Find screen the same way',
      (WidgetTester tester) async {
    final AppState s = _state();
    addTearDown(s.dispose);
    // Initial: Wallet + Notebook missing.
    await _show(tester, PocketMapScreen(state: s));
    expect(find.text('Last seen 08:12'), findsNWidgets(2));

    // Simulate a fresh scan where only Notebook is still missing.
    s.applyScenario('all_present');
    await tester.pumpAndSettle();
    expect(find.text('missing'), findsNothing);
    expect(s.missingItems, isEmpty);
    expect(find.text('Wallet'), findsOneWidget); // still listed, now present
  });
}
