/// One bag's data is keyed by its BLE id (e.g. `BagSense-68CC`). The simulator
/// seeds two bags; this is the default one (existing data was migrated here).
const String kDefaultBagId = 'BagSense-68CC';

/// The second simulator bag.
const String kSecondBagId = 'BagSense-9A99';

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
    this.description,
    this.size,
    this.color,
    this.registeredAt,
    this.bagId = kDefaultBagId,
  });

  /// Which bag this item belongs to (the BLE device id).
  final String bagId;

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

  /// Free-text note from the item form (e.g. "Bank kuasa 10,000 mAh · putih").
  final String? description;

  /// Size key: 'Kecil', 'Sederhana' or 'Besar'.
  final String? size;

  /// Colour hex string for the colour swatch (e.g. '#E64B2E').
  final String? color;

  /// Date the tag was registered.
  final DateTime? registeredAt;

  Item copyWith({
    String? id,
    String? name,
    String? epc,
    String? pocket,
    bool? present,
    String? category,
    DateTime? lastSeen,
    int? lastRssi,
    String? description,
    String? size,
    String? color,
    DateTime? registeredAt,
    String? bagId,
  }) {
    return Item(
      id: id ?? this.id,
      bagId: bagId ?? this.bagId,
      name: name ?? this.name,
      epc: epc ?? this.epc,
      pocket: pocket ?? this.pocket,
      present: present ?? this.present,
      category: category ?? this.category,
      lastSeen: lastSeen ?? this.lastSeen,
      lastRssi: lastRssi ?? this.lastRssi,
      description: description ?? this.description,
      size: size ?? this.size,
      color: color ?? this.color,
      registeredAt: registeredAt ?? this.registeredAt,
    );
  }

  @override
  String toString() => 'Item($id, $name, pocket: $pocket, present: $present)';
}
