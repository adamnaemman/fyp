// Supporting models for the v5 app: packing lists, last-seen locations,
// pocket history and the local activity log.

import 'dart:typed_data';

import 'item.dart';

/// Editable draft used by the AI review (5e), item form (5f), bulk review (5g)
/// and saved screen (5h) before an item is committed to the catalogue.
class ItemDraft {
  ItemDraft({
    required this.name,
    this.description = '',
    this.category = 'Lain-lain',
    this.pocket = 'A',
    this.imageBytes,
    this.epc,
    this.tagShort,
    this.qty = 1,
  });

  String name;
  String description;
  String category;
  String pocket;
  Uint8List? imageBytes;
  String? epc;
  String? tagShort;
  int qty;
}

/// GPS checkpoint for an item that went missing (phone GPS, not the bag).
class LastSeenLocation {
  const LastSeenLocation({
    required this.lat,
    required this.lng,
    required this.label,
    required this.time,
    this.shortLabel,
    this.accuracyM = 15,
    this.reasonSeconds = 15,
    this.distanceKm = 1.2,
    this.approximate = false,
    this.bagId = kDefaultBagId,
  });

  /// Which bag the missing item belongs to.
  final String bagId;

  /// True when the checkpoint came from an Approximate location grant or a
  /// low-accuracy fix — the UI must warn that it can be off by more than 1 km.
  final bool approximate;

  final double lat;
  final double lng;

  /// Human place name (e.g. "Depan KICT, IIUM · Gombak").
  final String label;

  /// Short place name used on the alert card (e.g. "KICT").
  final String? shortLabel;

  final DateTime time;
  final int accuracyM;

  /// Seconds the tag stayed unseen before the checkpoint was saved.
  final int reasonSeconds;

  /// Distance from the phone to the checkpoint, in km.
  final double distanceKm;

  String get mapsQuery => '$lat,$lng';
  String get shortPlace => shortLabel ?? label;
}

class PackingList {
  const PackingList({
    required this.id,
    required this.name,
    required this.items,
    this.key,
    this.active = false,
    this.lastUsed,
    this.bagId = kDefaultBagId,
  });

  /// Which bag this list belongs to.
  final String bagId;

  final String id;

  /// User-visible name used when [key] is null (user-created lists).
  final String name;

  /// Localisation key for the three built-in lists (lists.daily, ...).
  final String? key;

  /// Item names that belong to this list.
  final List<String> items;
  final bool active;
  final DateTime? lastUsed;

  PackingList copyWith({
    String? name,
    List<String>? items,
    bool? active,
    DateTime? lastUsed,
  }) {
    return PackingList(
      id: id,
      bagId: bagId,
      name: name ?? this.name,
      key: key,
      items: items ?? this.items,
      active: active ?? this.active,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }
}

/// One pocket-history entry for an item (screen "2b · Butiran tag").
class PocketMove {
  const PocketMove({required this.pocket, required this.time});
  final String pocket;
  final DateTime time;
}

/// A phone seen during a scan (screen "1 · Connect" / "Nearby bags").
class NearbyDevice {
  const NearbyDevice({
    required this.name,
    required this.lastSeen,
    this.paired = false,
    this.inRange = true,
  });

  final String name;
  final DateTime lastSeen;
  final bool paired;

  /// True when the last discovery found this bag (green dot); false shows
  /// "last seen X ago" (grey dot).
  final bool inRange;
}

/// Activity log entry types shown on the History screen.
enum LogType { scan, missing, added, pocket, removed }

class LogEntry {
  const LogEntry({
    required this.type,
    required this.time,
    this.itemName,
    this.present,
    this.total,
    this.pocket,
    this.zipOpen,
    this.note,
    this.bagId = kDefaultBagId,
  });

  /// Which bag this history entry belongs to.
  final String bagId;

  final LogType type;
  final DateTime time;
  final String? itemName;
  final int? present;
  final int? total;

  /// Pocket involved (missing item pocket or new pocket for a move).
  final String? pocket;

  /// Scan entries: whether the bag zipper was open (true) or closed (false).
  final bool? zipOpen;

  /// Extra detail for tag-registration entries (e.g. "EPC 2…0005 · Elektronik").
  final String? note;
}
