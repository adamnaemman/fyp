import 'package:bagsense_app/models/inventory_round.dart';
import 'package:bagsense_app/models/item.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:flutter_test/flutter_test.dart';

Item _item(String id, {required bool present}) {
  return Item(
    id: id,
    name: 'item-$id',
    epc: 'EPC-PLACEHOLDER-$id',
    pocket: 'A',
    present: present,
    lastSeen: DateTime(2026, 11, 7, 8, 12),
    lastRssi: -50,
  );
}

void main() {
  group('InventoryRound', () {
    test('presentCount dan totalCount dikira dari senarai item', () {
      final InventoryRound round = InventoryRound(
        timestamp: DateTime(2026, 11, 7, 10),
        items: <Item>[
          _item('1', present: true),
          _item('2', present: true),
          _item('3', present: false),
        ],
      );

      expect(round.presentCount, 2);
      expect(round.totalCount, 3);
      expect(round.missingItems.length, 1);
    });

    test('ubah satu item hadir kepada absent menurunkan kiraan (tiada field tersimpan)',
        () {
      final DateTime at = DateTime(2026, 11, 7, 10);
      final List<Item> items = <Item>[
        _item('1', present: true),
        _item('2', present: true),
        _item('3', present: true),
      ];
      final InventoryRound before =
          InventoryRound(timestamp: at, items: items);
      final InventoryRound after = InventoryRound(
        timestamp: at,
        items: <Item>[
          items[0],
          items[1].copyWith(present: false),
          items[2],
        ],
      );

      expect(before.presentCount, 3);
      expect(after.presentCount, 2);
      // Jumlah item tak berubah: kiraan turun kerana data berubah, bukan
      // kerana ada pembilang berasingan yang dikemas kini.
      expect(after.totalCount, before.totalCount);
    });
  });

  group('MockBleService', () {
    test('seed v5: 6 item, 4 hadir, Wallet & Notebook tiada', () async {
      final MockBleService service = MockBleService();
      addTearDown(service.dispose);

      final Future<InventoryRound> roundFuture = service.rounds.first;
      await service.scan();
      await service.connect();
      await service.requestInventory();
      final InventoryRound round = await roundFuture;

      expect(round.totalCount, 6);
      expect(round.presentCount, 4);

      final Item wallet = round.items.firstWhere((Item item) => item.name == 'Wallet');
      expect(wallet.present, isFalse);
      expect(wallet.pocket, 'A');
      expect(wallet.lastRssi, -41);

      final Item notebook = round.items.firstWhere((Item item) => item.name == 'Notebook');
      expect(notebook.present, isFalse);
      expect(notebook.pocket, 'C');
      expect(notebook.lastRssi, isNull);

      final Item charger = round.items.firstWhere((Item item) => item.name == 'Charger');
      expect(charger.present, isTrue);
      expect(charger.pocket, 'C');
      expect(charger.lastRssi, -72);
      expect(charger.lastSeen?.hour, 8);
      expect(charger.lastSeen?.minute, 12);
    });
  });
}
