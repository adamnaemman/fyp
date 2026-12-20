import 'item.dart';

/// Satu pusingan inventory (satu buka-tutup zip).
///
/// Kiraan hadir dan jumlah TIDAK disimpan sebagai field. Kedua-duanya dikira
/// dari senarai item setiap kali diakses, jadi mustahil kiraan bercanggah
/// dengan data (APP_SPEC.md: "Kiraan datang dari data, bukan hardcode").
class InventoryRound {
  const InventoryRound({
    required this.timestamp,
    required this.items,
  });

  final DateTime timestamp;
  final List<Item> items;

  /// Bilangan item yang hadir — hasil kiraan senarai, bukan nilai tersimpan.
  int get presentCount => items.where((Item item) => item.present).length;

  /// Jumlah item dalam round ini.
  int get totalCount => items.length;

  /// Item yang tiada dalam round ini.
  List<Item> get missingItems =>
      items.where((Item item) => !item.present).toList(growable: false);

  @override
  String toString() =>
      'InventoryRound($timestamp, $presentCount of $totalCount present)';
}
