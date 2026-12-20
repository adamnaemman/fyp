/// One tagged item inside the bag (or expected to be there).
///
/// The model has no UI logic; formatting is done in widgets so each displayed
/// string can be tested on its own.
class Item {
  const Item({
    required this.id,
    required this.name,
    required this.epc,
    required this.pocket,
    required this.present,
    this.category = 'Lain-lain',
    this.lastSeen,
    this.lastRssi,
  });

  final String id;
  final String name;

  /// UHF EPC. Demo items use a PLACEHOLDER until the firmware writes real tags.
  final String epc;

  /// Pocket label: 'A' (main), 'B' (front), 'C' (side).
  final String pocket;

  final bool present;

  /// Category key: Elektronik, Dokumen, Buku, Pakaian, Makanan/Minuman, Lain-lain.
  final String category;

  /// Time of the last tag read. `null` means never read.
  final DateTime? lastSeen;

  /// RSSI of the last read in dBm. `null` means no reading yet.
  final int? lastRssi;

  Item copyWith({
    String? id,
    String? name,
    String? epc,
    String? pocket,
    bool? present,
    String? category,
    DateTime? lastSeen,
    int? lastRssi,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      epc: epc ?? this.epc,
      pocket: pocket ?? this.pocket,
      present: present ?? this.present,
      category: category ?? this.category,
      lastSeen: lastSeen ?? this.lastSeen,
      lastRssi: lastRssi ?? this.lastRssi,
    );
  }

  @override
  String toString() => 'Item($id, $name, pocket: $pocket, present: $present)';
}
