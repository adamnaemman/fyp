import 'package:bagsense_app/screens/beg_tab.dart';
import 'package:bagsense_app/services/app_prefs.dart';
import 'package:bagsense_app/services/assistant_relay.dart';
import 'package:bagsense_app/services/assistant_service.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/services/permission_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:bagsense_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class _OfflineRelay extends AssistantRelay {
  @override
  Future<String> chat({
    required String question,
    required Map<String, dynamic> context,
    required String lang,
  }) async {
    throw AssistantRelayException('offline');
  }
}

AppState _state({AppPrefs? prefs, DateTime Function()? clock, FakeBleService? ble}) => AppState(
      service: ble ?? MockBleService(),
      clock: clock,
      permissions: FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.nearby: PermStatus.granted,
        AppPerm.location: PermStatus.granted,
      }),
      location: FakeLocationService(),
      prefs: prefs,
    );

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  // ------------------------------------------------------------ P1/P2 data
  group('P1/P2 — each bag has its own data', () {
    test('BagSense-68CC: Daily list, 6 items, Wallet + Notebook missing', () {
      final AppState s = _state();
      addTearDown(s.dispose);
      expect(s.selectedBagId, 'BagSense-68CC');
      expect(s.items.length, 6);
      expect(s.missingItems.map((i) => i.name).toSet(), <String>{'Wallet', 'Notebook'});
      expect(s.lists.map((l) => l.id), contains('daily'));
      expect(s.items.every((i) => i.bagId == 'BagSense-68CC'), isTrue);
      expect(s.lists.every((l) => l.bagId == 'BagSense-68CC'), isTrue);
    });

    test('BagSense-9A99: Trip list, 5 items, only Charger missing', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      await s.connectBag(deviceId: 'BagSense-9A99');
      expect(s.selectedDevice, 'BagSense-9A99');
      expect(s.selectedBagId, 'BagSense-9A99');
      expect(s.repo.activeBagId, 'BagSense-9A99');
      expect(s.items.length, 5);
      expect(s.items.map((i) => i.name).toSet(), <String>{'Passport', 'Wallet', 'Phone', 'Water bottle', 'Charger'});
      expect(s.missingItems.map((i) => i.name).toList(), <String>['Charger']);
      expect(s.presentCount, 4);
      expect(s.lists.map((l) => l.id).toList(), <String>['trip']);
      expect(s.activeList!.id, 'trip');
      expect(s.activeList!.items, containsAll(<String>['Passport', 'Charger']));
      expect(s.items.every((i) => i.bagId == 'BagSense-9A99'), isTrue);
      // Pocket map + last location follow the selected bag.
      expect(s.lastSeenFor('Charger')?.shortLabel, 'Library');
      expect(s.lastSeenFor('Wallet'), isNull); // Wallet's checkpoint belongs to 68CC
      expect(s.pocketHistoryFor('Charger').length, 3);
    });

    test('switching back to 68CC restores its own data (nothing mixed)', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      await s.connectBag(deviceId: 'BagSense-9A99');
      expect(s.items.length, 5);
      await s.disconnectBag();
      await s.connectBag(deviceId: 'BagSense-68CC');
      expect(s.selectedBagId, 'BagSense-68CC');
      expect(s.items.length, 6);
      expect(s.items.any((i) => i.name == 'Passport'), isFalse);
      expect(s.missingItems.map((i) => i.name).toSet(), <String>{'Wallet', 'Notebook'});
    });

    test('history is filtered per bag', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      final List<String?> log68 = s.log.map((e) => e.itemName).toList();
      expect(log68, contains('Wallet'));
      expect(log68, contains('Charger'));
      expect(log68, isNot(contains('Passport')));
      expect(s.rounds, isEmpty); // seeded history lives in the log

      await s.connectBag(deviceId: 'BagSense-9A99');
      final List<String?> log99 = s.log.map((e) => e.itemName).toList();
      expect(log99, contains('Passport'));
      expect(log99, contains('Charger'));
      expect(log99, isNot(contains('Wallet'))); // Wallet entries were 68CC's
      expect(s.log.every((e) => e.bagId == 'BagSense-9A99'), isTrue);
    });

    test('Assistant answers only about the selected bag', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      final AssistantService svc = AssistantService(state: s, relay: _OfflineRelay());
      final AssistantReply r68 = await svc.send('What is missing?');
      expect(r68.text, contains('Wallet'));
      expect(r68.text, contains('Notebook'));

      await s.connectBag(deviceId: 'BagSense-9A99');
      final AssistantReply r99 = await svc.send('What is missing?');
      expect(r99.text, contains('1 missing from the bag'));
      expect(r99.text, contains('Charger'));
      expect(r99.text, isNot(contains('Wallet')));
      expect(r99.text, isNot(contains('Notebook')));
      final AssistantReply where = await svc.send('Where is Passport?');
      expect(where.text, contains('Passport'));
      expect(where.text, isNot(contains('not in the bag')));
    });

    testWidgets('P6 widget: 68CC vs 9A99 show different item sets on the Bag tab', (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state();
      addTearDown(s.dispose);
      await tester.runAsync(() => s.connectBag(deviceId: 'BagSense-68CC'));

      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: BgScaffold(child: BegTab(state: s))));
      await tester.pumpAndSettle();
      expect(find.text('BagSense-68CC'), findsOneWidget);
      expect(find.text('4 of 6 present'), findsOneWidget);
      expect(find.text('Notebook'), findsOneWidget);
      expect(find.text('Passport'), findsNothing);

      final AppState s2 = _state();
      addTearDown(s2.dispose);
      await tester.runAsync(() => s2.connectBag(deviceId: 'BagSense-9A99'));
      await tester.pumpWidget(MaterialApp(
        key: const ValueKey<String>('bag-9a99'),
        theme: buildTheme(),
        home: BgScaffold(child: BegTab(state: s2)),
      ));
      await tester.pumpAndSettle();
      expect(find.text('BagSense-9A99'), findsOneWidget);
      expect(find.text('4 of 5 present'), findsOneWidget);
      expect(find.text('Passport'), findsOneWidget);
      expect(find.text('Notebook'), findsNothing);
      expect(find.text('Trip'), findsOneWidget); // the active list chip of 9A99
    });
  });

  // ------------------------------------------------------------ P3/P4
  group('P3/P4 — nearby bags', () {
    test('refresh re-evaluates seeded bags and never connects or selects', () async {
      DateTime now = DateTime(2026, 12, 22, 14, 41);
      final AppState s = _state(clock: () => now);
      addTearDown(s.dispose);

      NearbyDevice d68() => s.nearbyBags.firstWhere((d) => d.name == 'BagSense-68CC');
      NearbyDevice d99() => s.nearbyBags.firstWhere((d) => d.name == 'BagSense-9A99');
      expect(d68().inRange, isTrue);
      expect(d99().inRange, isFalse);
      final DateTime seen99 = d99().lastSeen;

      now = now.add(const Duration(minutes: 10));
      await s.refreshNearby();
      expect(d68().inRange, isTrue);
      expect(d68().lastSeen, now); // updated to "now"
      expect(d99().inRange, isFalse);
      expect(d99().lastSeen, seen99);
      expect(s.selectedDevice, isNull); // never auto-selects
      expect(s.isConnected, isFalse); // never auto-connects
    });

    test('rename persists and is shown with the id', () async {
      final AppPrefs prefs = AppPrefs.memory();
      final AppState s = _state(prefs: prefs);
      addTearDown(s.dispose);
      expect(s.bagLabel('BagSense-9A99'), isNull);

      await s.renameBag('BagSense-9A99', 'Beg Trip');
      expect(s.bagLabel('BagSense-9A99'), 'Beg Trip');
      expect(s.bagTitle('BagSense-9A99'), 'Beg Trip');

      final AppState again = _state(prefs: prefs);
      addTearDown(again.dispose);
      expect(again.bagLabel('BagSense-9A99'), 'Beg Trip');

      // Clearing the label removes it.
      await again.renameBag('BagSense-9A99', '  ');
      expect(again.bagLabel('BagSense-9A99'), isNull);
    });

    test('forget hides the bag, persists, and falls back to the default bag if selected', () async {
      final AppPrefs prefs = AppPrefs.memory();
      final AppState s = _state(prefs: prefs);
      addTearDown(s.dispose);
      await s.connectBag(deviceId: 'BagSense-9A99');
      expect(s.selectedBagId, 'BagSense-9A99');

      await s.forgetBag('BagSense-9A99');
      expect(s.nearbyBags.any((d) => d.name == 'BagSense-9A99'), isFalse);
      expect(s.selectedBagId, 'BagSense-68CC'); // fell back
      expect(s.items.length, 6);

      final AppState again = _state(prefs: prefs);
      addTearDown(again.dispose);
      expect(again.nearbyBags.any((d) => d.name == 'BagSense-9A99'), isFalse);
      expect(again.nearbyBags.any((d) => d.name == 'BagSense-68CC'), isTrue);
    });

    test('refresh does not change the selected bag even when 68CC is discovered', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      await s.connectBag(deviceId: 'BagSense-9A99');
      await s.disconnectBag();
      await s.refreshNearby();
      expect(s.selectedDevice, 'BagSense-9A99');
      expect(s.selectedBagId, 'BagSense-9A99');
    });
  });
}
