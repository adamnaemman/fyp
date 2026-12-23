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

  /// All bags' data, keyed by bag id (the BLE device id, e.g. BagSense-68CC).
  final Map<String, _BagData> _bags = <String, _BagData>{};
  String _activeBagId = kDefaultBagId;
  final List<NearbyDevice> _devices = <NearbyDevice>[];
  List<RegistryTag> _registry = const <RegistryTag>[];

  // ------------------------------------------------------------------ bags
  /// The bag the screens are showing. Existing data lives in the default bag.
  String get activeBagId => _activeBagId;

  /// Switches every bag-scoped getter/mutation to [bagId]. Unknown bags start
  /// with an empty list; the two simulator bags are seeded on demand.
  void selectBag(String bagId) {
    if (bagId.isEmpty) return;
    _activeBagId = bagId;
    _ensureBag(bagId);
  }

  _BagData get _d => _ensureBag(_activeBagId);

  _BagData _ensureBag(String bagId) {
    _BagData? d = _bags[bagId];
    if (d != null) return d;
    d = _BagData();
    _bags[bagId] = d;
    if (bagId == kDefaultBagId) {
      _seedInto(d, bagId, _clock());
    } else if (bagId == kSecondBagId) {
      _seedIntoSecond(d, bagId, _clock());
    }
    return d;
  }

  /// All items / lists of one bag without switching the active bag.
  List<Item> itemsOfBag(String bagId) => List<Item>.unmodifiable(_ensureBag(bagId).items);
  List<PackingList> listsOfBag(String bagId) => List<PackingList>.unmodifiable(_ensureBag(bagId).lists);
  List<LogEntry> logOfBag(String bagId) => List<LogEntry>.unmodifiable(_ensureBag(bagId).log);
  List<InventoryRound> roundsOfBag(String bagId) => List<InventoryRound>.unmodifiable(_ensureBag(bagId).rounds);

  // ------------------------------------------------------------------ getters
  List<Item> get items => List<Item>.unmodifiable(_d.items);
  List<PackingList> get lists => List<PackingList>.unmodifiable(_d.lists);
  List<LogEntry> get log => List<LogEntry>.unmodifiable(_d.log);
  List<InventoryRound> get rounds => List<InventoryRound>.unmodifiable(_d.rounds);
  List<NearbyDevice> get nearbyDevices => List<NearbyDevice>.unmodifiable(_devices);
  List<RegistryTag> get registry => List<RegistryTag>.unmodifiable(_registry);
  bool get hasRound => _d.hasRound;
  DateTime? get lastSync => _d.lastSync;
  bool get isEmpty => _d.items.isEmpty && _d.lists.isEmpty && _d.lastSeen.isEmpty && _d.log.isEmpty;

  int get totalCount => _d.items.length;
  int get presentCount => _d.items.where((Item i) => i.present).length;
  List<Item> get missingItems => _d.items.where((Item i) => !i.present).toList(growable: false);
  bool get hasMissing => _d.hasRound && missingItems.isNotEmpty;

  /// Items ordered by signal strength (strongest first).
  List<Item> get signalItems {
    final List<Item> withRssi = _d.items.where((Item i) => i.lastRssi != null).toList();
    withRssi.sort((Item a, Item b) => (b.lastRssi!).compareTo(a.lastRssi!));
    return withRssi;
  }

  /// Items the latest scan actually detected (present with a reading),
  /// strongest signal first. A missing tag has no reading, so it never shows
  /// up here even when an old RSSI is still stored on the item.
  List<Item> get detectedItems {
    final List<Item> out = _d.items
        .where((Item i) => i.present && i.lastRssi != null)
        .toList();
    out.sort((Item a, Item b) => b.lastRssi!.compareTo(a.lastRssi!));
    return out;
  }

  List<Item> get itemsWithReading => signalItems;

  List<Item> itemsInPocket(String pocket) =>
      _d.items.where((Item i) => i.pocket == pocket).toList(growable: false);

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

  LastSeenLocation? lastSeenFor(String name) => _d.lastSeen[name];
  Map<String, LastSeenLocation> get allLastSeen => Map<String, LastSeenLocation>.unmodifiable(_d.lastSeen);

  List<PocketMove> pocketHistoryFor(String name) =>
      List<PocketMove>.unmodifiable(_d.pocketHistory[name] ?? const <PocketMove>[]);

  Item? itemByName(String name) {
    for (final Item i in _d.items) {
      if (i.name == name) return i;
    }
    return null;
  }

  PackingList? listById(String id) {
    for (final PackingList l in _d.lists) {
      if (l.id == id) return l;
    }
    return null;
  }

  PackingList get dailyList => _d.lists.firstWhere(
        (PackingList l) => l.id == 'daily',
        orElse: () => _d.lists.isNotEmpty
            ? _d.lists.first
            : PackingList(id: 'daily', key: 'lists.daily', name: 'Harian', items: const <String>[], bagId: _activeBagId),
      );

  PackingList? get activeList {
    for (final PackingList l in _d.lists) {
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
  ///
  /// Seeds BOTH simulator bags: the default bag (BagSense-68CC — Daily list,
  /// 6 items, Wallet + Notebook missing) and BagSense-9A99 (Trip list, 5
  /// items, only Charger missing). Existing data lives in the default bag,
  /// so nothing that was there before is lost.
  void seed({DateTime? now, String registryCsv = kRegistrySeedCsv}) {
    _registry = parseRegistryCsv(registryCsv);
    final DateTime n = now ?? _clock();
    final String prev = _activeBagId;
    final _BagData first = _BagData();
    _seedInto(first, kDefaultBagId, n);
    _bags[kDefaultBagId] = first;
    final _BagData second = _BagData();
    _seedIntoSecond(second, kSecondBagId, n);
    _bags[kSecondBagId] = second;
    _activeBagId = prev;
    _ensureBag(prev);

    _devices.clear();
    _devices.addAll(<NearbyDevice>[
      NearbyDevice(name: kDefaultBagId, lastSeen: n.subtract(const Duration(minutes: 2)), inRange: true),
      NearbyDevice(name: kSecondBagId, lastSeen: n.subtract(const Duration(minutes: 5)), inRange: false),
    ]);
  }

  void _seedInto(_BagData d, String bagId, DateTime n) {
    final DateTime readAt = DateTime(n.year, n.month, n.day, 8, 12);
    String epcFor(int index) {
      if (index < _registry.length) return formatEpc(_registry[index].epc);
      return 'E280 6A96 0000 8027 FFFF 0009';
    }

    // id, name, pocket, category, present, rssi, registered day, note
    // A missing tag has no reading: Wallet is seeded without an RSSI.
    final List<List<Object?>> seeds = <List<Object?>>[
      <Object?>['1', 'Wallet', 'A', 'Lain-lain', false, null, 1, null],
      <Object?>['2', 'Keys', 'A', 'Lain-lain', true, -58, 1, null],
      <Object?>['3', 'Phone', 'B', 'Elektronik', true, -62, 2, null],
      <Object?>['4', 'Water bottle', 'B', 'Makanan/Minuman', true, -66, 1, null],
      <Object?>['5', 'Notebook', 'C', 'Buku', false, null, 5, null],
      <Object?>['6', 'Charger', 'C', 'Elektronik', true, -72, 4, 'Pengecas 20W · putih'],
    ];
    d.items.clear();
    for (int i = 0; i < seeds.length; i++) {
      final List<Object?> s = seeds[i];
      d.items.add(Item(
        id: s[0] as String,
        bagId: bagId,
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

    // The checkpoint is recorded at the scan that found the tag missing, so
    // its time is the bag's last scan (same clock the Bag tab shows).
    final DateTime seenAt = DateTime(n.year, n.month, n.day, 9, 41);
    d.lastSeen.clear();
    for (final String name in <String>['Wallet', 'Notebook']) {
      d.lastSeen[name] = LastSeenLocation(
        bagId: bagId,
        lat: 3.25264,
        lng: 101.73728,
        label: 'Depan KICT, IIUM · Gombak',
        shortLabel: 'KICT',
        time: seenAt,
        accuracyM: 15,
      );
    }

    d.pocketHistory.clear();
    d.pocketHistory['Charger'] = <PocketMove>[
      PocketMove(pocket: 'C', time: readAt),
      PocketMove(pocket: 'B', time: DateTime(2026, 12, 2, 14, 20)),
      PocketMove(pocket: 'A', time: DateTime(2026, 12, 1, 9, 5)),
    ];
    for (final Item i in d.items) {
      if (i.name == 'Charger') continue;
      d.pocketHistory[i.name] = <PocketMove>[PocketMove(pocket: i.pocket, time: readAt)];
    }

    d.lists.clear();
    d.lists.addAll(<PackingList>[
      PackingList(
        id: 'daily',
        bagId: bagId,
        key: 'lists.daily',
        name: 'Harian',
        items: <String>['Wallet', 'Keys', 'Phone', 'Water bottle', 'Notebook', 'Charger'],
        active: true,
        lastUsed: DateTime(n.year, n.month, n.day, 9, 41),
      ),
      PackingList(
        id: 'class',
        bagId: bagId,
        key: 'lists.class',
        name: 'Kelas pagi',
        items: <String>['Phone', 'Water bottle', 'Notebook', 'Charger'],
        active: false,
        lastUsed: DateTime(2026, 12, 16, 18, 30),
      ),
      PackingList(
        id: 'trip',
        bagId: bagId,
        key: 'lists.trip',
        name: 'Perjalanan',
        items: <String>['Wallet', 'Keys', 'Phone', 'Water bottle', 'Notebook'],
        active: false,
        lastUsed: DateTime(2026, 12, 12, 18, 20),
      ),
    ]);

    final DateTime today0941 = DateTime(n.year, n.month, n.day, 9, 41);
    final DateTime yesterday1820 = DateTime(n.year, n.month, n.day - 1, 18, 20);
    d.log.clear();
    d.log.addAll(<LogEntry>[
      LogEntry(
        type: LogType.scan,
        bagId: bagId,
        time: today0941,
        present: 4,
        total: 6,
        zipOpen: false,
        itemName: 'Wallet',
        pocket: 'A',
      ),
      LogEntry(type: LogType.missing, bagId: bagId, time: today0941, itemName: 'Wallet', pocket: 'A'),
      LogEntry(type: LogType.scan, bagId: bagId, time: readAt, present: 6, total: 6, zipOpen: true),
      LogEntry(
        type: LogType.added,
        bagId: bagId,
        time: DateTime(n.year, n.month, n.day, 8, 5),
        itemName: 'Charger',
        note: 'EPC ${L.epcShort(d.items[5].epc)} · Elektronik',
      ),
      LogEntry(type: LogType.scan, bagId: bagId, time: yesterday1820, present: 6, total: 6, zipOpen: false),
    ]);
    d.rounds.clear();
    d.hasRound = true;
    d.lastSync = today0941;
  }

  /// BagSense-9A99 (P2): Trip list, 5 items, all present except Charger.
  /// Its own history, pocket map and last-seen checkpoint follow this bag.
  void _seedIntoSecond(_BagData d, String bagId, DateTime n) {
    final DateTime readAt = DateTime(n.year, n.month, n.day, 9, 2);
    String epcFor(int index) {
      if (index < _registry.length) return formatEpc(_registry[index].epc);
      return 'E280 6A96 0000 8027 FFFF 0009';
    }

    // id, name, pocket, category, present, rssi, registered day, note
    final List<List<Object?>> seeds = <List<Object?>>[
      <Object?>['p1', 'Passport', 'A', 'Dokumen', true, -49, 3, null],
      <Object?>['p2', 'Wallet', 'A', 'Lain-lain', true, -53, 1, null],
      <Object?>['p3', 'Phone', 'B', 'Elektronik', true, -60, 2, null],
      <Object?>['p4', 'Water bottle', 'B', 'Makanan/Minuman', true, -64, 1, null],
      <Object?>['p5', 'Charger', 'C', 'Elektronik', false, null, 4, 'Pengecas 20W · putih'],
    ];
    d.items.clear();
    for (int i = 0; i < seeds.length; i++) {
      final List<Object?> s = seeds[i];
      d.items.add(Item(
        id: s[0] as String,
        bagId: bagId,
        name: s[1] as String,
        pocket: s[2] as String,
        category: s[3] as String,
        present: s[4] as bool,
        lastRssi: s[5] as int?,
        lastSeen: readAt,
        epc: epcFor(i),
        registeredAt: DateTime(2026, 12, s[6] as int, 8, 40),
        description: s[7] as String?,
      ));
    }

    final DateTime checkpointAt = DateTime(n.year, n.month, n.day, 9, 25);
    d.lastSeen.clear();
    d.lastSeen['Charger'] = LastSeenLocation(
      bagId: bagId,
      lat: 3.25013,
      lng: 101.73652,
      label: 'Perpustakaan, IIUM · Gombak',
      shortLabel: 'Library',
      time: checkpointAt,
      accuracyM: 18,
    );

    d.pocketHistory.clear();
    d.pocketHistory['Charger'] = <PocketMove>[
      PocketMove(pocket: 'C', time: readAt),
      PocketMove(pocket: 'B', time: DateTime(n.year, n.month, n.day - 2, 16, 15)),
      PocketMove(pocket: 'A', time: DateTime(2026, 12, 3, 10, 0)),
    ];
    for (final Item i in d.items) {
      if (i.name == 'Charger') continue;
      d.pocketHistory[i.name] = <PocketMove>[PocketMove(pocket: i.pocket, time: readAt)];
    }

    d.lists.clear();
    d.lists.add(PackingList(
      id: 'trip',
      bagId: bagId,
      key: 'lists.trip',
      name: 'Perjalanan',
      items: <String>['Passport', 'Wallet', 'Phone', 'Water bottle', 'Charger'],
      active: true,
      lastUsed: DateTime(n.year, n.month, n.day, 9, 25),
    ));

    final DateTime today0925 = DateTime(n.year, n.month, n.day, 9, 25);
    final DateTime yesterday1600 = DateTime(n.year, n.month, n.day - 1, 16, 0);
    d.log.clear();
    d.log.addAll(<LogEntry>[
      LogEntry(
        type: LogType.scan,
        bagId: bagId,
        time: today0925,
        present: 4,
        total: 5,
        zipOpen: false,
        itemName: 'Charger',
        pocket: 'C',
      ),
      LogEntry(type: LogType.missing, bagId: bagId, time: today0925, itemName: 'Charger', pocket: 'C'),
      LogEntry(type: LogType.scan, bagId: bagId, time: readAt, present: 5, total: 5, zipOpen: true),
      LogEntry(
        type: LogType.added,
        bagId: bagId,
        time: DateTime(n.year, n.month, n.day - 3, 8, 30),
        itemName: 'Passport',
        note: 'EPC ${L.epcShort(d.items[0].epc)} · Dokumen',
      ),
      LogEntry(type: LogType.scan, bagId: bagId, time: yesterday1600, present: 5, total: 5, zipOpen: false),
    ]);
    d.rounds.clear();
    d.hasRound = true;
    d.lastSync = today0925;
  }

  /// Wipes every dataset (Settings → Delete my data), in every bag.
  void clearAll() {
    _bags.clear();
    // Keep an empty store per known bag so the seed is not resurrected.
    _bags[kDefaultBagId] = _emptyStore(kDefaultBagId);
    _bags[kSecondBagId] = _emptyStore(kSecondBagId);
    _devices.clear();
  }

  _BagData _emptyStore(String bagId) => _BagData();

  // ------------------------------------------------------------------ rounds
  /// Applies one inventory round: merges the reported items, records the log
  /// entries and returns the items that were present before and are missing
  /// now (the caller saves the GPS checkpoint for them).
  List<Item> applyRound(InventoryRound round) {
    final Map<String, bool> wasPresent = <String, bool>{
      for (final Item i in _d.items) i.name: i.present,
    };
    final Map<String, Item> byName = <String, Item>{for (final Item i in _d.items) i.name: i};
    final List<Item> newlyMissing = <Item>[];
    for (final Item r in round.items) {
      final Item? old = byName[r.name];
      final Item merged = old == null
          ? r.copyWith(bagId: _activeBagId)
          : Item(
              id: old.id,
              bagId: old.bagId,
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
      final int idx = _d.items.indexWhere((Item i) => i.name == r.name);
      if (idx >= 0) {
        _d.items[idx] = merged;
      } else {
        _d.items.add(merged);
      }
      if (wasPresent[r.name] == true && !r.present) {
        newlyMissing.add(merged);
        _d.log.insert(
          0,
          LogEntry(type: LogType.missing, bagId: _activeBagId, time: round.timestamp, itemName: r.name, pocket: merged.pocket),
        );
      }
    }
    _d.rounds.insert(0, round);
    _d.hasRound = true;
    _d.lastSync = round.timestamp;
    final Item? firstMissing = missingItems.isEmpty ? null : missingItems.first;
    _d.log.insert(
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
    if (_d.log.length > 40) {
      _d.log.removeRange(40, _d.log.length);
    }
  }

  // ------------------------------------------------------------------ devices
  /// Remembered / nearby bags (global, not per-bag data).
  void addDevice(String name, DateTime at, {bool paired = false, bool inRange = true}) {
    final int i = _devices.indexWhere((NearbyDevice d) => d.name == name);
    final NearbyDevice next = NearbyDevice(name: name, lastSeen: at, paired: paired, inRange: inRange);
    if (i >= 0) {
      _devices[i] = next;
    } else {
      _devices.insert(0, next);
    }
  }

  void removeDevice(String name) {
    _devices.removeWhere((NearbyDevice d) => d.name == name);
  }

  /// Applies one discovery result: every found bag becomes in-range and its
  /// lastSeen is now; known bags that were not found become out-of-range.
  /// Newly found BagSense bags are added. Never connects.
  void applyNearbyScan(Set<String> found, DateTime at) {
    for (int i = 0; i < _devices.length; i++) {
      final NearbyDevice d = _devices[i];
      final bool hit = found.contains(d.name);
      _devices[i] = NearbyDevice(
        name: d.name,
        lastSeen: hit ? at : d.lastSeen,
        paired: d.paired,
        inRange: hit,
      );
    }
    for (final String name in found) {
      if (_devices.every((NearbyDevice d) => d.name != name)) {
        _devices.add(NearbyDevice(name: name, lastSeen: at, inRange: true));
      }
    }
  }

  /// Simulator refresh: re-evaluates the seeded bags — BagSense-68CC is in
  /// range (lastSeen = now), BagSense-9A99 stays out of range (last seen 5 min
  /// ago the first time, then keeps its previous time).
  void refreshNearbySimulator(DateTime now) {
    applyNearbyScan(<String>{kDefaultBagId}, now);
    for (int i = 0; i < _devices.length; i++) {
      final NearbyDevice d = _devices[i];
      if (d.name == kSecondBagId) {
        final DateTime seen = d.inRange ? now : (d.lastSeen.isAfter(now.subtract(const Duration(minutes: 5))) ? now.subtract(const Duration(minutes: 5)) : d.lastSeen);
        _devices[i] = NearbyDevice(name: d.name, lastSeen: seen, paired: d.paired, inRange: false);
      }
    }
  }

  // ------------------------------------------------------------------ mutations
  void setLastSeen(String name, LastSeenLocation? location) {
    if (location == null) {
      _d.lastSeen.remove(name);
    } else {
      _d.lastSeen[name] = location;
    }
  }

  void changePocket(String itemName, String pocket) {
    final Item? item = itemByName(itemName);
    if (item == null) return;
    final int idx = _d.items.indexWhere((Item i) => i.name == itemName);
    final DateTime at = _clock();
    _d.items[idx] = item.copyWith(pocket: pocket);
    final List<PocketMove> hist = <PocketMove>[...?_d.pocketHistory[itemName]];
    if (hist.isEmpty || hist.first.pocket != pocket) {
      hist.insert(0, PocketMove(pocket: pocket, time: at));
    }
    _d.pocketHistory[itemName] = hist;
    _d.log.insert(0, LogEntry(type: LogType.pocket, bagId: _activeBagId, time: at, itemName: itemName, pocket: pocket));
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
        bagId: _activeBagId,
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
      _d.items.add(item);
      _d.pocketHistory[trimmed] = <PocketMove>[PocketMove(pocket: pocket, time: at)];
    }
    if (addToList) {
      final String targetId = listId ?? (activeList?.id ?? 'daily');
      final int li = _d.lists.indexWhere((PackingList l) => l.id == targetId);
      if (li >= 0) {
        final PackingList l = _d.lists[li];
        if (!l.items.contains(trimmed)) {
          final List<String> next = <String>[...l.items, trimmed];
          _d.lists[li] = l.copyWith(items: next, lastUsed: at);
        }
      }
    }
    _d.log.insert(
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
    final int idx = _d.items.indexWhere((Item i) => i.name == currentName);
    if (idx < 0) return false;
    final Item old = _d.items[idx];
    final String nextName = (name ?? old.name).trim().isEmpty ? old.name : (name ?? old.name).trim();
    if (nextName != currentName && itemByName(nextName) != null) return false;
    _d.items[idx] = Item(
      id: old.id,
      bagId: old.bagId,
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
      for (int li = 0; li < _d.lists.length; li++) {
        final PackingList l = _d.lists[li];
        if (l.items.contains(currentName)) {
          _d.lists[li] = l.copyWith(
            items: l.items.map((String n) => n == currentName ? nextName : n).toList(growable: false),
          );
        }
      }
      final LastSeenLocation? loc = _d.lastSeen.remove(currentName);
      if (loc != null) _d.lastSeen[nextName] = loc;
      final List<PocketMove>? hist = _d.pocketHistory.remove(currentName);
      if (hist != null) _d.pocketHistory[nextName] = hist;
    }
    return true;
  }

  /// Removes an item from the catalogue, every packing list, and its saved
  /// last-seen location.
  bool removeItem(String name) {
    final int idx = _d.items.indexWhere((Item i) => i.name == name);
    if (idx < 0) return false;
    _d.items.removeAt(idx);
    _d.lastSeen.remove(name);
    _d.pocketHistory.remove(name);
    for (int li = 0; li < _d.lists.length; li++) {
      final PackingList l = _d.lists[li];
      if (l.items.contains(name)) {
        _d.lists[li] = l.copyWith(
          items: l.items.where((String n) => n != name).toList(growable: false),
          lastUsed: _clock(),
        );
      }
    }
    _d.log.insert(0, LogEntry(type: LogType.removed, bagId: _activeBagId, time: _clock(), itemName: name));
    _trimLog();
    return true;
  }

  PackingList addList(String name) {
    final DateTime at = _clock();
    final PackingList l = PackingList(
      id: 'list-${at.microsecondsSinceEpoch}',
      bagId: _activeBagId,
      name: name.trim().isEmpty ? 'Senarai' : name.trim(),
      items: const <String>[],
      lastUsed: at,
    );
    _d.lists.add(l);
    return l;
  }

  void setActiveList(String id) {
    for (int li = 0; li < _d.lists.length; li++) {
      final PackingList l = _d.lists[li];
      _d.lists[li] = l.copyWith(active: l.id == id);
    }
  }

  void toggleListItem(String listId, String itemName) {
    final int li = _d.lists.indexWhere((PackingList l) => l.id == listId);
    if (li < 0) return;
    final PackingList l = _d.lists[li];
    final List<String> next = <String>[...l.items];
    if (next.contains(itemName)) {
      next.remove(itemName);
    } else {
      next.add(itemName);
      if (itemByName(itemName) == null) {
        final DateTime at = _clock();
        _d.items.add(Item(
          id: 'list-${at.microsecondsSinceEpoch}',
          bagId: _activeBagId,
          name: itemName,
          epc: '—',
          pocket: 'A',
          present: true,
          category: 'Lain-lain',
          lastSeen: at,
        ));
      }
    }
    _d.lists[li] = l.copyWith(items: next, lastUsed: _clock());
  }

  /// Next demo EPC for a newly registered tag (`…FFFF 0005` onwards).
  String nextDemoEpc() {
    int max = 4;
    for (final Item i in _d.items) {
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
    for (final Item i in _d.items) {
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
        for (final Item i in _d.items)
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
        for (final PackingList l in _d.lists)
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
        for (final MapEntry<String, LastSeenLocation> e in _d.lastSeen.entries)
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
        for (final LogEntry e in _d.log)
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

/// One bag's complete dataset: items, lists, rounds, checkpoints, pocket
/// history and the activity log. Kept per bag id so nothing leaks between bags.
class _BagData {
  final List<Item> items = <Item>[];
  final List<PackingList> lists = <PackingList>[];
  final Map<String, LastSeenLocation> lastSeen = <String, LastSeenLocation>{};
  final Map<String, List<PocketMove>> pocketHistory = <String, List<PocketMove>>{};
  final List<LogEntry> log = <LogEntry>[];
  final List<InventoryRound> rounds = <InventoryRound>[];
  bool hasRound = false;
  DateTime? lastSync;
}
