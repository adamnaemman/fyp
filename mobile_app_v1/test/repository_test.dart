import 'package:bagsense_app/data/bag_repository.dart';
import 'package:bagsense_app/data/registry_seed.dart';
import 'package:bagsense_app/models/inventory_round.dart';
import 'package:bagsense_app/models/item.dart';
import 'package:bagsense_app/models/scan_reading.dart';
import 'package:bagsense_app/services/permission_service.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

InventoryRound _round({
  required DateTime at,
  required bool keysPresent,
  required bool chargerPresent,
}) {
  Item it(String id, String name, String epc, String pocket, bool present, int? rssi, String cat) =>
      Item(id: id, name: name, epc: epc, pocket: pocket, present: present, lastRssi: rssi, category: cat, lastSeen: at);

  return InventoryRound(
    timestamp: at,
    readings: <ScanReading>[
      ScanReading(epc: 'e1', rssi: -41, present: true, at: at),
      ScanReading(epc: 'e2', rssi: keysPresent ? -58 : null, present: keysPresent, at: at),
      ScanReading(epc: 'e6', rssi: chargerPresent ? -72 : null, present: chargerPresent, at: at),
    ],
    items: <Item>[
      it('1', 'Wallet', 'e1', 'A', true, -41, 'Lain-lain'),
      it('2', 'Keys', 'e2', 'A', keysPresent, keysPresent ? -58 : null, 'Lain-lain'),
      it('3', 'Phone', 'e3', 'B', true, -62, 'Elektronik'),
      it('4', 'Water bottle', 'e4', 'B', true, -66, 'Makanan/Minuman'),
      it('5', 'Notebook', 'e5', 'C', false, null, 'Buku'),
      it('6', 'Charger', 'e6', 'C', chargerPresent, chargerPresent ? -72 : null, 'Elektronik'),
    ],
  );
}

void main() {
  group('Registry seed', () {
    test('parses the registry CSV (BOM + quoted notes) into 5 tags', () {
      final List<RegistryTag> tags = parseRegistryCsv(kRegistrySeedCsv);
      expect(tags.length, 5);
      expect(tags.first.label, '1');
      expect(tags.first.epc, 'E2806A9600005027E7A2D891');
      expect(tags[2].epc, 'E2806A9600005027E7A2D491');
      expect(formatEpc('E2806A9600005027E7A2D891'), 'E280 6A96 0000 5027 E7A2 D891');
    });

    test('repository seeds items with the registry EPCs and 4 of 6 present', () {
      final BagRepository repo = BagRepository(clock: () => DateTime(2026, 12, 22, 9, 41));
      repo.seed();
      expect(repo.registry.length, 5);
      expect(repo.items.length, 6);
      expect(repo.presentCount, 4);
      expect(repo.missingItems.map((Item i) => i.name).toSet(), <String>{'Wallet', 'Notebook'});
      expect(repo.itemByName('Wallet')!.epc, formatEpc('E2806A9600005027E7A2D891'));
      expect(repo.itemByName('Keys')!.epc, formatEpc('E2806A9600004027E7A2D091'));
      expect(repo.itemByName('Charger')!.epc, isNotEmpty);
      expect(repo.lists.length, 3);
      expect(repo.lists.first.active, isTrue);
    });
  });

  group('Phase 1 — one scan round updates every derived count / status', () {
    final DateTime t0 = DateTime(2026, 12, 22, 9, 41);

    AppState newState(List<InventoryRound> rounds) => AppState(
          service: FakeBleService(rounds: rounds),
          clock: () => t0,
          permissions: FakePermissionService(statuses: <AppPerm, PermStatus>{
            AppPerm.nearby: PermStatus.granted,
            AppPerm.location: PermStatus.granted,
          }),
          location: FakeLocationService(),
        );

    test('round 1 (Keys missing): checklist, pocket map, find, missing, history all agree', () async {
      final AppState s = newState(<InventoryRound>[
        _round(at: t0, keysPresent: false, chargerPresent: false),
      ]);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      await s.connectBag();
      await s.requestScan();

      // catalogue counts
      expect(s.totalCount, 6);
      expect(s.presentCount, 3);
      expect(s.missingItems.map((Item i) => i.name).toSet(), <String>{'Keys', 'Notebook', 'Charger'});
      expect(s.hasMissing, isTrue);

      // checklist rows read from the same list
      expect(s.items.firstWhere((Item i) => i.name == 'Keys').present, isFalse);
      expect(s.items.firstWhere((Item i) => i.name == 'Charger').present, isFalse);
      expect(s.items.firstWhere((Item i) => i.name == 'Phone').present, isTrue);

      // pocket map (itemsInPocket + counts)
      expect(s.itemsInPocket('A').map((Item i) => i.name).toSet(), <String>{'Wallet', 'Keys'});
      expect(s.itemsInPocket('A').where((Item i) => i.present).map((Item i) => i.name).toList(), <String>['Wallet']);
      expect(s.itemsInPocket('B').every((Item i) => i.present), isTrue);
      expect(s.itemsInPocket('C').where((Item i) => !i.present).map((Item i) => i.name).toSet(), <String>{'Notebook', 'Charger'});

      // find in bag: strongest signal excludes the missing Keys and Charger
      expect(s.signalItems.first.name, 'Wallet');
      expect(s.signalItems.any((Item i) => i.name == 'Keys'), isFalse);
      expect(s.signalItems.map((Item i) => i.name).toList(), <String>['Wallet', 'Phone', 'Water bottle']);

      // missing screen data: last-seen checkpoint for the newly missing Keys
      expect(s.lastSeenFor('Keys'), isNotNull);
      expect(s.lastSeenFor('Keys')!.lat, closeTo(3.11, 1e-9));

      // history log: scan entry 3 of 6 first, then missing entry for Keys
      expect(s.log.first.type, LogType.scan);
      expect(s.log.first.present, 3);
      expect(s.log.first.total, 6);
      final Set<String?> missingLogNames = s.log
          .where((LogEntry e) => e.type == LogType.missing)
          .take(2)
          .map((LogEntry e) => e.itemName)
          .toSet();
      expect(missingLogNames, <String>{'Keys', 'Charger'});

      // rounds + readings kept in the repository
      expect(s.rounds.length, 1);
      expect(s.rounds.first.readings.length, 3);
    });

    test('round 2 (all back): every derived status flips back consistently', () async {
      final AppState s = newState(<InventoryRound>[
        _round(at: t0, keysPresent: false, chargerPresent: false),
        _round(at: t0.add(const Duration(minutes: 1)), keysPresent: true, chargerPresent: true),
      ]);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      await s.connectBag();
      await s.requestScan();
      expect(s.presentCount, 3);

      await s.requestScan();

      expect(s.presentCount, 5);
      expect(s.missingItems.map((Item i) => i.name).toSet(), <String>{'Notebook'});
      expect(s.itemByName('Keys')!.present, isTrue);
      expect(s.signalItems.any((Item i) => i.name == 'Keys'), isTrue);
      expect(s.log.first.present, 5);
      expect(s.log.first.total, 6);
      expect(s.lastSeenFor('Charger'), isNotNull);
      expect(s.rounds.length, 2);
    });

    test('packing-list counts follow the same repository (lists tab)', () async {
      final AppState s = newState(<InventoryRound>[
        _round(at: t0, keysPresent: false, chargerPresent: false),
      ]);
      addTearDown(s.dispose);
      await s.refreshPermissions();
      await s.connectBag();
      await s.requestScan();

      expect(s.listCategoryCounts(s.dailyList), <String, int>{
        'Lain-lain': 2,
        'Elektronik': 2,
        'Makanan/Minuman': 1,
        'Buku': 1,
      });
      expect(s.itemsOfList(s.listById('class')!).map((Item i) => i.name).toList(),
          <String>['Phone', 'Water bottle', 'Notebook', 'Charger']);
      expect(s.itemsOfList(s.listById('class')!).where((Item i) => i.present).length, 2);
    });
  });

  group('Repository mutations (shared by all screens)', () {
    test('updateItem renames everywhere; removeItem drops from lists and checkpoints', () {
      final BagRepository repo = BagRepository(clock: () => DateTime(2026, 12, 22, 9, 41));
      repo.seed();
      expect(repo.updateItem('Keys', name: 'House keys', pocket: 'C'), isTrue);
      expect(repo.itemByName('Keys'), isNull);
      expect(repo.itemByName('House keys')!.pocket, 'C');
      expect(repo.listById('daily')!.items, contains('House keys'));
      expect(repo.listById('daily')!.items, isNot(contains('Keys')));
      expect(repo.pocketHistoryFor('House keys'), isNotEmpty);

      expect(repo.removeItem('House keys'), isTrue);
      expect(repo.itemByName('House keys'), isNull);
      expect(repo.listById('daily')!.items, isNot(contains('House keys')));
      expect(repo.log.first.type, LogType.removed);
    });

    test('setActiveList switches the single active list', () {
      final BagRepository repo = BagRepository();
      repo.seed();
      repo.setActiveList('class');
      expect(repo.lists.where((PackingList l) => l.active).map((PackingList l) => l.id), <String>['class']);
      expect(repo.activeList!.id, 'class');
    });

    test('MockBleService still provides the demo rounds (4 of 6) with readings model available', () async {
      final AppState s = AppState(service: MockBleService());
      addTearDown(s.dispose);
      expect(s.presentCount, 4);
      expect(s.totalCount, 6);
    });
  });
}
