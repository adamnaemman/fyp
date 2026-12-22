import 'dart:convert';

import '../l10n.dart';
import '../models/bagsense_models.dart';
import '../models/inventory_round.dart';
import '../models/item.dart';
import '../models/scan_reading.dart';
import 'registry_seed.dart';

/// Single data layer for the app: items (catalogue), packing lists, inventory
/// rounds (with raw [ScanReading]s), last-seen checkpoints, pocket history and
/// the activity log.
///
/// Every screen reads through `AppState`, which delegates to this repository.
/// Counts are always derived from the item list (never stored), so changing
/// one scan round updates every count / status at once.
class BagRepository {
  BagRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  final List<Item> _items = <Item>[];
  final List<PackingList> _lists = <PackingList>[];
  final Map<String, LastSeenLocation> _lastSeen = <String, LastSeenLocation>{};
  final Map<String, List<PocketMove>> _pocketHistory = <String, List<PocketMove>>{};
  final List<LogEntry> _log = <LogEntry>[];
  final List<InventoryRound> _rounds = <InventoryRound>[];
  final List<NearbyDevice> _devices = <NearbyDevice>[];
  bool _hasRound = false;
  DateTime? _lastSync;
  List<RegistryTag> _registry = const <RegistryTag>[];

  // ------------------------------------------------------------------ getters
  List<Item> get items => List<Item>.unmodifiable(_items);
  List<PackingList> get lists => List<PackingList>.unmodifiable(_lists);
  List<LogEntry> get log => List<LogEntry>.unmodifiable(_log);
  List<InventoryRound> get rounds => List<InventoryRound>.unmodifiable(_rounds);
  List<NearbyDevice> get nearbyDevices => List<NearbyDevice>.unmodifiable(_devices);
  List<RegistryTag> get registry => List<RegistryTag>.unmodifiable(_registry);
  bool get hasRound => _hasRound;
  DateTime? get lastSync => _lastSync;
  bool get isEmpty => _items.isEmpty && _lists.isEmpty && _lastSeen.isEmpty && _log.isEmpty;

  int get totalCount => _items.length;
  int get presentCount => _items.where((Item i) => i.present).length;
  List<Item> get missingItems => _items.where((Item i) => !i.present).toList(growable: false);
  bool get hasMissing => _hasRound && missingItems.isNotEmpty;

  /// Items ordered by signal strength (strongest first).
  List<Item> get signalItems {
    final List<Item> withRssi = _items.where((Item i) => i.lastRssi != null).toList();
    withRssi.sort((Item a, Item b) => (b.lastRssi!).compareTo(a.lastRssi!));
    return withRssi;
  }

  List<Item> get itemsWithReading => signalItems;

  List<Item> itemsInPocket(String pocket) =>
      _items.where((Item i) => i.pocket == pocket).toList(growable: false);

  int pocketUpdateMinute(String pocket) {
    final List<Item> inPocket = itemsInPocket(pocket);
    int? latest;
    for (final Item i in inPocket) {
      final DateTime? t = i.lastSeen;
      if (t != null) {
        final int m = t.hour * 60 + t.minute;
        if (latest == null || m > latest) latest = m;
      }
    }
    final DateTime n = _clock();
    return latest ?? (n.hour * 60 + n.minute);
  }

  LastSeenLocation? lastSeenFor(String name) => _lastSeen[name];
  Map<String, LastSeenLocation> get allLastSeen => Map<String, LastSeenLocation>.unmodifiable(_lastSeen);

  List<PocketMove> pocketHistoryFor(String name) =>
      List<PocketMove>.unmodifiable(_pocketHistory[name] ?? const <PocketMove>[]);

  Item? itemByName(String name) {
    for (final Item i in _items) {
      if (i.name == name) return i;
    }
    return null;
  }

  PackingList? listById(String id) {
    for (final PackingList l in _lists) {
      if (l.id == id) return l;
    }
    return null;
  }

  PackingList get dailyList =>
      _lists.firstWhere((PackingList l) => l.id == 'daily', orElse: () => _lists.first);

  PackingList? get activeList {
    for (final PackingList l in _lists) {
      if (l.active) return l;
    }
    return null;
  }

  /// Number of items in a packing list grouped by category, in catalogue order.
  Map<String, int> listCategoryCounts(PackingList list) {
    final Map<String, int> out = <String, int>{};
    for (final String name in list.items) {
      final Item? it = itemByName(name);
      final String cat = it?.category ?? 'Lain-lain';
      out[cat] = (out[cat] ?? 0) + 1;
    }
    return out;
  }

  List<Item> itemsOfList(PackingList list) {
    final List<Item> out = <Item>[];
    for (final String name in list.items) {
      final Item? it = itemByName(name);
      if (it != null) out.add(it);
    }
    return out;
  }

  // ------------------------------------------------------------------ seeding
  /// Demo dataset. EPCs come from the registry CSV (the bring-up registry has
  /// five tags); the sixth item keeps the FigCraft demo EPC.
  void seed({DateTime? now, String registryCsv = kRegistrySeedCsv}) {
    _registry = parseRegistryCsv(registryCsv);
    final DateTime n = now ?? _clock();
    final DateTime readAt = DateTime(n.year, n.month, n.day, 8, 12);
    String epcFor(int index) {
      if (index < _registry.length) return formatEpc(_registry[index].epc);
      return 'E280 6A96 0000 8027 FFFF 0009';
    }

    // id, name, pocket, category, present, rssi, registered day, note
    final List<List<Object?>> seeds = <List<Object?>>[
      <Object?>['1', 'Wallet', 'A', 'Lain-lain', false, -41, 1, null],
      <Object?>['2', 'Keys', 'A', 'Lain-lain', true, -58, 1, null],
      <Object?>['3', 'Phone', 'B', 'Elektronik', true, -62, 2, null],
      <Object?>['4', 'Water bottle', 'B', 'Makanan/Minuman', true, -66, 1, null],
      <Object?>['5', 'Notebook', 'C', 'Buku', false, null, 5, null],
      <Object?>['6', 'Charger', 'C', 'Elektronik', true, -72, 4, 'Pengecas 20W · putih'],
    ];
    _items.clear();
    for (int i = 0; i < seeds.length; i++) {
      final List<Object?> s = seeds[i];
      _items.add(Item(
        id: s[0] as String,
        name: s[1] as String,
        pocket: s[2] as String,
        category: s[3] as String,
        present: s[4] as bool,
        lastRssi: s[5] as int?,
        lastSeen: readAt,
        epc: epcFor(i),
        registeredAt: DateTime(2026, 12, s[6] as int, 9, 5),
        description: s[7] as String?,
      ));
    }

    final DateTime seenAt = DateTime(n.year, n.month, n.day, 10, 2);
    _lastSeen.clear();
    for (final String name in <String>['Wallet', 'Notebook']) {
      _lastSeen[name] = LastSeenLocation(
        lat: 3.25264,
        lng: 101.73728,
        label: 'Depan KICT, IIUM · Gombak',
        shortLabel: 'KICT',
        time: seenAt,
        accuracyM: 15,
        reasonSeconds: 15,
        distanceKm: 1.2,
      );
    }

    _pocketHistory.clear();
    _pocketHistory['Charger'] = <PocketMove>[
      PocketMove(pocket: 'C', time: readAt),
      PocketMove(pocket: 'B', time: DateTime(2026, 12, 2, 14, 20)),
      PocketMove(pocket: 'A', time: DateTime(2026, 12, 1, 9, 5)),
    ];
    for (final Item i in _items) {
      if (i.name == 'Charger') continue;
      _pocketHistory[i.name] = <PocketMove>[PocketMove(pocket: i.pocket, time: readAt)];
    }

    _lists.clear();
    _lists.addAll(<PackingList>[
      PackingList(
        id: 'daily',
        key: 'lists.daily',
        name: 'Harian',
        items: <String>['Wallet', 'Keys', 'Phone', 'Water bottle', 'Notebook', 'Charger'],
        active: true,
        lastUsed: DateTime(n.year, n.month, n.day, 9, 41),
      ),
      PackingList(
        id: 'class',
        key: 'lists.class',
        name: 'Kelas pagi',
        items: <String>['Phone', 'Water bottle', 'Notebook', 'Charger'],
        active: false,
        lastUsed: DateTime(2026, 12, 16, 18, 30),
      ),
      PackingList(
        id: 'trip',
        key: 'lists.trip',
        name: 'Perjalanan',
        items: <String>['Wallet', 'Keys', 'Phone', 'Water bottle', 'Notebook'],
        active: false,
        lastUsed: DateTime(2026, 12, 12, 18, 20),
      ),
    ]);

    _devices.clear();
    _devices.addAll(<NearbyDevice>[
      NearbyDevice(name: 'BagSense-68CC', lastSeen: n.subtract(const Duration(minutes: 2))),
      NearbyDevice(name: 'BagSense-9A99', lastSeen: n.subtract(const Duration(minutes: 5))),
    ]);

    final DateTime today0941 = DateTime(n.year, n.month, n.day, 9, 41);
    final DateTime yesterday1820 = DateTime(n.year, n.month, n.day - 1, 18, 20);
    _log.clear();
    _log.addAll(<LogEntry>[
      LogEntry(
        type: LogType.scan,
        time: today0941,
        present: 4,
        total: 6,
        zipOpen: false,
        itemName: 'Wallet',
        pocket: 'A',
      ),
      LogEntry(type: LogType.missing, time: today0941, itemName: 'Wallet', pocket: 'A'),
      LogEntry(type: LogType.scan, time: readAt, present: 6, total: 6, zipOpen: true),
      LogEntry(
        type: LogType.added,
        time: DateTime(n.year, n.month, n.day, 8, 5),
        itemName: 'Charger',
        note: 'EPC ${L.epcShort(_items[5].epc)} · Elektronik',
      ),
      LogEntry(type: LogType.scan, time: yesterday1820, present: 6, total: 6, zipOpen: false),
    ]);
    _rounds.clear();
    _hasRound = true;
    _lastSync = today0941;
  }

  /// Wipes every dataset (Settings → Delete my data).
  void clearAll() {
    _items.clear();
    _lists.clear();
    _lastSeen.clear();
    _pocketHistory.clear();
    _log.clear();
    _rounds.clear();
    _devices.clear();
    _hasRound = false;
    _lastSync = null;
  }

  // ------------------------------------------------------------------ rounds
  /// Applies one inventory round: merges the reported items, records the log
  /// entries and returns the items that were present before and are missing
  /// now (the caller saves the GPS checkpoint for them).
  List<Item> applyRound(InventoryRound round) {
    final Map<String, bool> wasPresent = <String, bool>{
      for (final Item i in _items) i.name: i.present,
    };
    final Map<String, Item> byName = <String, Item>{for (final Item i in _items) i.name: i};
    final List<Item> newlyMissing = <Item>[];
    for (final Item r in round.items) {
      final Item? old = byName[r.name];
      final Item merged = old == null
          ? r
          : Item(
              id: old.id,
              name: r.name,
              epc: old.epc,
              pocket: old.pocket,
              present: r.present,
              category: old.category,
              lastSeen: r.lastSeen ?? old.lastSeen,
              // A missing tag has no current RSSI — do not keep a stale value.
              lastRssi: r.present ? (r.lastRssi ?? old.lastRssi) : null,
              description: old.description,
              size: old.size,
              color: old.color,
              registeredAt: old.registeredAt,
            );
      final int idx = _items.indexWhere((Item i) => i.name == r.name);
      if (idx >= 0) {
        _items[idx] = merged;
      } else {
        _items.add(merged);
      }
      if (wasPresent[r.name] == true && !r.present) {
        newlyMissing.add(merged);
        _log.insert(
          0,
          LogEntry(type: LogType.missing, time: round.timestamp, itemName: r.name, pocket: merged.pocket),
        );
      }
    }
    _rounds.insert(0, round);
    _hasRound = true;
    _lastSync = round.timestamp;
    final Item? firstMissing = missingItems.isEmpty ? null : missingItems.first;
    _log.insert(
      0,
      LogEntry(
        type: LogType.scan,
        time: round.timestamp,
        present: presentCount,
        total: totalCount,
        zipOpen: true,
        itemName: firstMissing?.name,
        pocket: firstMissing?.pocket,
      ),
    );
    _trimLog();
    return newlyMissing;
  }

  void _trimLog() {
    if (_log.length > 40) {
      _log.removeRange(40, _log.length);
    }
  }

  // ------------------------------------------------------------------ devices
  void addDevice(String name, DateTime at, {bool paired = false}) {
    final int i = _devices.indexWhere((NearbyDevice d) => d.name == name);
    final NearbyDevice next = NearbyDevice(name: name, lastSeen: at, paired: paired);
    if (i >= 0) {
      _devices[i] = next;
    } else {
      _devices.insert(0, next);
    }
  }

  // ------------------------------------------------------------------ mutations
  void setLastSeen(String name, LastSeenLocation? location) {
    if (location == null) {
      _lastSeen.remove(name);
    } else {
      _lastSeen[name] = location;
    }
  }

  void changePocket(String itemName, String pocket) {
    final Item? item = itemByName(itemName);
    if (item == null) return;
    final int idx = _items.indexWhere((Item i) => i.name == itemName);
    final DateTime at = _clock();
    _items[idx] = item.copyWith(pocket: pocket);
    final List<PocketMove> hist = <PocketMove>[...?_pocketHistory[itemName]];
    if (hist.isEmpty || hist.first.pocket != pocket) {
      hist.insert(0, PocketMove(pocket: pocket, time: at));
    }
    _pocketHistory[itemName] = hist;
    _log.insert(0, LogEntry(type: LogType.pocket, time: at, itemName: itemName, pocket: pocket));
    _trimLog();
  }

  /// Adds an item to the catalogue and optionally to a packing list.
  Item? addItem({
    required String name,
    required String category,
    required String pocket,
    String? listId,
    bool addToList = true,
    String? description,
    String? size,
    String? color,
    String? epc,
    String? listNote,
  }) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final DateTime at = _clock();
    Item? item = itemByName(trimmed);
    if (item == null) {
      item = Item(
        id: 'manual-${at.microsecondsSinceEpoch}',
        name: trimmed,
        epc: epc ?? '—',
        pocket: pocket,
        present: true,
        category: category,
        lastSeen: at,
        description: description,
        size: size,
        color: color,
        registeredAt: at,
      );
      _items.add(item);
      _pocketHistory[trimmed] = <PocketMove>[PocketMove(pocket: pocket, time: at)];
    }
    if (addToList) {
      final String targetId = listId ?? (activeList?.id ?? 'daily');
      final int li = _lists.indexWhere((PackingList l) => l.id == targetId);
      if (li >= 0) {
        final PackingList l = _lists[li];
        if (!l.items.contains(trimmed)) {
          final List<String> next = <String>[...l.items, trimmed];
          _lists[li] = l.copyWith(items: next, lastUsed: at);
        }
      }
    }
    _log.insert(
      0,
      LogEntry(
        type: LogType.added,
        time: at,
        itemName: trimmed,
        note: listNote ?? 'EPC ${L.epcShort(epc ?? '—')} · $category',
      ),
    );
    _trimLog();
    return item;
  }

  /// Bulk add used by "5g · Semakan banyak" (one entry per draft).
  void addDrafts(List<ItemDraft> drafts, {String? listId}) {
    for (final ItemDraft d in drafts) {
      final String nm = d.qty > 1 ? '${d.name} ×${d.qty}' : d.name;
      addItem(
        name: nm,
        category: d.category,
        pocket: d.pocket,
        listId: listId,
        addToList: true,
        description: d.description,
        epc: d.epc,
      );
    }
  }

  /// Edits an item. A renamed item is renamed in every packing list.
  bool updateItem(
    String currentName, {
    String? name,
    String? category,
    String? pocket,
    String? description,
    String? size,
    String? color,
    String? epc,
  }) {
    final int idx = _items.indexWhere((Item i) => i.name == currentName);
    if (idx < 0) return false;
    final Item old = _items[idx];
    final String nextName = (name ?? old.name).trim().isEmpty ? old.name : (name ?? old.name).trim();
    if (nextName != currentName && itemByName(nextName) != null) return false;
    _items[idx] = Item(
      id: old.id,
      name: nextName,
      epc: epc ?? old.epc,
      pocket: pocket ?? old.pocket,
      present: old.present,
      category: category ?? old.category,
      lastSeen: old.lastSeen,
      lastRssi: old.lastRssi,
      description: description ?? old.description,
      size: size ?? old.size,
      color: color ?? old.color,
      registeredAt: old.registeredAt,
    );
    if (nextName != currentName) {
      for (int li = 0; li < _lists.length; li++) {
        final PackingList l = _lists[li];
        if (l.items.contains(currentName)) {
          _lists[li] = l.copyWith(
            items: l.items.map((String n) => n == currentName ? nextName : n).toList(growable: false),
          );
        }
      }
      final LastSeenLocation? loc = _lastSeen.remove(currentName);
      if (loc != null) _lastSeen[nextName] = loc;
      final List<PocketMove>? hist = _pocketHistory.remove(currentName);
      if (hist != null) _pocketHistory[nextName] = hist;
    }
    return true;
  }

  /// Removes an item from the catalogue, every packing list, and its saved
  /// last-seen location.
  bool removeItem(String name) {
    final int idx = _items.indexWhere((Item i) => i.name == name);
    if (idx < 0) return false;
    _items.removeAt(idx);
    _lastSeen.remove(name);
    _pocketHistory.remove(name);
    for (int li = 0; li < _lists.length; li++) {
      final PackingList l = _lists[li];
      if (l.items.contains(name)) {
        _lists[li] = l.copyWith(
          items: l.items.where((String n) => n != name).toList(growable: false),
          lastUsed: _clock(),
        );
      }
    }
    _log.insert(0, LogEntry(type: LogType.removed, time: _clock(), itemName: name));
    _trimLog();
    return true;
  }

  PackingList addList(String name) {
    final DateTime at = _clock();
    final PackingList l = PackingList(
      id: 'list-${at.microsecondsSinceEpoch}',
      name: name.trim().isEmpty ? 'Senarai' : name.trim(),
      items: const <String>[],
      lastUsed: at,
    );
    _lists.add(l);
    return l;
  }

  void setActiveList(String id) {
    for (int li = 0; li < _lists.length; li++) {
      final PackingList l = _lists[li];
      _lists[li] = l.copyWith(active: l.id == id);
    }
  }

  void toggleListItem(String listId, String itemName) {
    final int li = _lists.indexWhere((PackingList l) => l.id == listId);
    if (li < 0) return;
    final PackingList l = _lists[li];
    final List<String> next = <String>[...l.items];
    if (next.contains(itemName)) {
      next.remove(itemName);
    } else {
      next.add(itemName);
      if (itemByName(itemName) == null) {
        final DateTime at = _clock();
        _items.add(Item(
          id: 'list-${at.microsecondsSinceEpoch}',
          name: itemName,
          epc: '—',
          pocket: 'A',
          present: true,
          category: 'Lain-lain',
          lastSeen: at,
        ));
      }
    }
    _lists[li] = l.copyWith(items: next, lastUsed: _clock());
  }

  /// Next demo EPC for a newly registered tag (`…FFFF 0005` onwards).
  String nextDemoEpc() {
    int max = 4;
    for (final Item i in _items) {
      final Match? m = RegExp(r'FFFF\s+([0-9A-Fa-f]{4})$').firstMatch(i.epc);
      if (m != null) {
        final int v = int.tryParse(m.group(1)!, radix: 16) ?? 0;
        if (v > max) max = v;
      }
    }
    return 'E280 6A96 0000 8027 FFFF ${(max + 1).toRadixString(16).toUpperCase().padLeft(4, '0')}';
  }

  // ------------------------------------------------------------------ export
  static String _csv(String v) {
    if (v.contains(',') || v.contains('"') || v.contains('\n')) {
      return '"${v.replaceAll('"', '""')}"';
    }
    return v;
  }

  /// CSV of the catalogue (Settings → Export data).
  String exportCsv() {
    final StringBuffer b = StringBuffer('id,name,epc,pocket,category,present,last_rssi,last_seen\n');
    for (final Item i in _items) {
      b.writeln(<String>[
        _csv(i.id),
        _csv(i.name),
        _csv(i.epc),
        _csv(i.pocket),
        _csv(i.category),
        '${i.present}',
        i.lastRssi?.toString() ?? '',
        i.lastSeen?.toIso8601String() ?? '',
      ].join(','));
    }
    return b.toString();
  }

  /// Full JSON export: items, lists, last-seen checkpoints, pocket history, log.
  String exportJson() {
    return jsonEncode(<String, dynamic>{
      'exportedAt': _clock().toIso8601String(),
      'items': <Map<String, dynamic>>[
        for (final Item i in _items)
          <String, dynamic>{
            'id': i.id,
            'name': i.name,
            'epc': i.epc,
            'pocket': i.pocket,
            'category': i.category,
            'present': i.present,
            'lastRssi': i.lastRssi,
            'lastSeen': i.lastSeen?.toIso8601String(),
            'description': i.description,
          },
      ],
      'lists': <Map<String, dynamic>>[
        for (final PackingList l in _lists)
          <String, dynamic>{
            'id': l.id,
            'name': l.name,
            'key': l.key,
            'items': l.items,
            'active': l.active,
            'lastUsed': l.lastUsed?.toIso8601String(),
          },
      ],
      'lastSeen': <String, dynamic>{
        for (final MapEntry<String, LastSeenLocation> e in _lastSeen.entries)
          e.key: <String, dynamic>{
            'lat': e.value.lat,
            'lng': e.value.lng,
            'label': e.value.label,
            'time': e.value.time.toIso8601String(),
            'accuracyM': e.value.accuracyM,
            'approximate': e.value.approximate,
          },
      },
      'log': <Map<String, dynamic>>[
        for (final LogEntry e in _log)
          <String, dynamic>{
            'type': e.type.name,
            'time': e.time.toIso8601String(),
            'itemName': e.itemName,
            'present': e.present,
            'total': e.total,
            'pocket': e.pocket,
          },
      ],
    });
  }
}
