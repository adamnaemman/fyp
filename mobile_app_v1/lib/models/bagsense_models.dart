// Supporting models for the v5 app: packing lists, last-seen locations and
// the local activity log.

class LastSeenLocation {
  const LastSeenLocation({
    required this.lat,
    required this.lng,
    required this.label,
    required this.time,
    this.accuracyM = 15,
  });

  final double lat;
  final double lng;

  /// Human place name (e.g. "Depan KICT, IIUM · Gombak").
  final String label;
  final DateTime time;
  final int accuracyM;

  String get mapsQuery => '$lat,$lng';
}

class PackingList {
  const PackingList({
    required this.id,
    required this.name,
    required this.items,
    this.key,
    this.active = false,
    this.lastUsed,
  });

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
      name: name ?? this.name,
      key: key,
      items: items ?? this.items,
      active: active ?? this.active,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }
}

/// Activity log entry types shown on the Settings screen.
enum LogType { scan, missing, added, pocket, removed }

class LogEntry {
  const LogEntry({required this.type, required this.time, this.itemName, this.present, this.total});

  final LogType type;
  final DateTime time;
  final String? itemName;
  final int? present;
  final int? total;
}
