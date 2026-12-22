import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n.dart';
import '../models/bagsense_models.dart';
import '../models/inventory_round.dart';
import '../models/item.dart';
import '../services/ble_service.dart';
import '../services/ble_service_factory.dart';

export '../models/bagsense_models.dart';

/// App version shown on the Settings screen (kept in sync with pubspec.yaml).
const String kAppVersion = '1.2.0';

/// Single source of truth for the v5 UI: items, lists, language, onboarding,
/// permissions, last-seen locations, pocket history, activity log and BLE.
class AppState extends ChangeNotifier {
  AppState({BleService? service, DateTime Function()? clock})
      : _service = service ?? createBleService(),
        _clock = clock ?? DateTime.now {
    _connectionSubscription = _service.connectionState.listen(_onConnectionState);
    _deviceSubscription = _service.discoveredDevices.listen(_onDevice);
    _roundSubscription = _service.rounds.listen(_onRound);
    _seedData();
    unawaited(_service.setExpected(_items));
  }

  final BleService _service;
  final DateTime Function() _clock;

  late final StreamSubscription<BleConnectionState> _connectionSubscription;
  late final StreamSubscription<String> _deviceSubscription;
  late final StreamSubscription<InventoryRound> _roundSubscription;

  static const List<String> kCategories = <String>[
    'Elektronik',
    'Dokumen',
    'Buku',
    'Pakaian',
    'Makanan/Minuman',
    'Lain-lain',
  ];

  /// Category chips shown on the review / form screens (the three most used).
  static const List<String> kTopCategories = <String>['Elektronik', 'Dokumen', 'Buku'];

  static const List<String> kPockets = <String>['A', 'B', 'C'];
  static const List<String> kSizes = <String>['Kecil', 'Sederhana', 'Besar'];

  /// Colour swatch palette on "5f · Borang barang".
  static const List<int> kColors = <int>[
    0xFFE8502F,
    0xFFE58AA0,
    0xFF4F7B3A,
    0xFFF2A97A,
    0xFF8A6A55,
    0xFF3A1F0F,
  ];

  final List<NearbyDevice> _devices = <NearbyDevice>[];
  final List<Item> _items = <Item>[];
  final List<PackingList> _lists = <PackingList>[];
  final List<LogEntry> _log = <LogEntry>[];
  final Map<String, LastSeenLocation> _lastSeen = <String, LastSeenLocation>{};
  final Map<String, List<PocketMove>> _pocketHistory = <String, List<PocketMove>>{};

  BleConnectionState _connectionState = BleConnectionState.disconnected;
  DateTime? _lastSync;
  String _status = '';
  bool _mockOn = false;
  bool _disposed = false;
  bool _searching = false;
  bool _inventoryBusy = false;
  bool _hasRound = false;
  String _lang = L.en;
  bool _tourSeen = false;
  int? _tourStep;

  // Onboarding + permissions state.
  bool _onboarded = false;
  bool _btOff = false;
  bool _gpsGranted = false;
  bool _leftBehindAlert = true;
  String _wifiNetwork = 'KICT-Guest';

  Completer<void>? _roundWaiter;

  // ------------------------------------------------------------- getters
  String get lang => _lang;
  bool get tourSeen => _tourSeen;
  int? get tourStep => _tourStep;
  bool get onboarded => _onboarded;
  bool get btOff => _btOff;
  bool get gpsGranted => _gpsGranted;
  bool get leftBehindAlert => _leftBehindAlert;
  String get wifiNetwork => _wifiNetwork;
  BleConnectionState get connectionState => _connectionState;
  bool get isConnected => _connectionState == BleConnectionState.connected;
  bool get isSearching => _searching;
  bool get inventoryBusy => _inventoryBusy;
  bool get hasRound => _hasRound;
  DateTime? get lastSync => _lastSync;
  String get status => _status;
  bool get mockOn => _mockOn;
  DateTime get now => _clock();

  List<NearbyDevice> get nearbyDevices => List<NearbyDevice>.unmodifiable(_devices);
  List<String> get devices => _devices.map((NearbyDevice d) => d.name).toList(growable: false);
  List<Item> get items => List<Item>.unmodifiable(_items);
  List<PackingList> get lists => List<PackingList>.unmodifiable(_lists);
  List<LogEntry> get log => List<LogEntry>.unmodifiable(_log);

  int get totalCount => _items.length;
  int get presentCount => _items.where((Item i) => i.present).length;
  List<Item> get missingItems => _items.where((Item i) => !i.present).toList(growable: false);
  bool get hasMissing => _hasRound && missingItems.isNotEmpty;

  /// Items ordered by signal strength (strongest first), for the Find tab.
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

  /// The demo foreign tag shown on "5d · Tag asing".
  String get foreignEpc => 'E2806A96 0000 9027 FFFF 0099';
  int get foreignReads => 3;
  int get foreignRssi => -58;
  DateTime get foreignSeen => DateTime(now.year, now.month, now.day, 9, 44);

  PackingList? listById(String id) {
    for (final PackingList l in _lists) {
      if (l.id == id) return l;
    }
    return null;
  }

  PackingList get dailyList => _lists.firstWhere(
        (PackingList l) => l.id == 'daily',
        orElse: () => _lists.first,
      );

  String t(String key, {Map<String, String>? args}) => L.t(key, _lang, args: args);

  String timeLabel(DateTime time) => L.timeLabel(time, _lang, now: _clock());

  String listTitle(PackingList l) {
    if (l.key != null && L.has(l.key!)) return t(l.key!);
    return l.name;
  }

  /// Short title used on the lists tab cards ("Harian", "Kelas pagi", ...).
  String listShortTitle(PackingList l) {
    if (l.key != null && L.has('${l.key!}.short')) return t('${l.key!}.short');
    return l.name;
  }

  Item? itemByName(String name) {
    for (final Item i in _items) {
      if (i.name == name) return i;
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

  // ------------------------------------------------------------- seeding
  void _seedData() {
    final DateTime n = _clock();
    final DateTime readAt = DateTime(n.year, n.month, n.day, 8, 12);
    // id, name, pocket, category, present, rssi, epc suffix, registered, note
    const List<List<Object?>> seeds = <List<Object?>>[
      <Object?>['1', 'Wallet', 'A', 'Lain-lain', false, -41, '0004', 1, null],
      <Object?>['2', 'Keys', 'A', 'Lain-lain', true, -58, '0005', 1, null],
      <Object?>['3', 'Phone', 'B', 'Elektronik', true, -62, '0006', 2, null],
      <Object?>['4', 'Water bottle', 'B', 'Makanan/Minuman', true, -66, '0007', 1, null],
      <Object?>['5', 'Notebook', 'C', 'Buku', false, null, '0008', 5, null],
      <Object?>[
        '6',
        'Charger',
        'C',
        'Elektronik',
        true,
        -72,
        '0009',
        4,
        'Pengecas 20W · putih',
      ],
    ];
    for (final List<Object?> s in seeds) {
      _items.add(Item(
        id: s[0] as String,
        name: s[1] as String,
        pocket: s[2] as String,
        category: s[3] as String,
        present: s[4] as bool,
        lastRssi: s[5] as int?,
        lastSeen: readAt,
        epc: 'E2806A96 0000 8027 FFFF ${s[6] as String}',
        registeredAt: DateTime(2026, 12, s[7] as int, 9, 5),
        description: s[8] as String?,
      ));
    }

    final DateTime seenAt = DateTime(n.year, n.month, n.day, 10, 2);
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

    // Pocket history (newest first): Charger moved A -> B -> C like FigCraft 2b.
    _pocketHistory['Charger'] = <PocketMove>[
      PocketMove(pocket: 'C', time: readAt),
      PocketMove(pocket: 'B', time: DateTime(2026, 12, 2, 14, 20)),
      PocketMove(pocket: 'A', time: DateTime(2026, 12, 1, 9, 5)),
    ];
    for (final Item i in _items) {
      if (i.name == 'Charger') continue;
      _pocketHistory[i.name] = <PocketMove>[PocketMove(pocket: i.pocket, time: readAt)];
    }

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
        active: true,
        lastUsed: DateTime(2026, 12, 16, 18, 30),
      ),
      PackingList(
        id: 'trip',
        key: 'lists.trip',
        name: 'Perjalanan',
        items: <String>['Wallet', 'Keys', 'Phone', 'Water bottle', 'Notebook'],
        lastUsed: DateTime(2026, 12, 12, 18, 20),
      ),
    ]);

    // Demo devices remembered from earlier scans (FigCraft "1 · Connect").
    _devices.addAll(<NearbyDevice>[
      NearbyDevice(name: 'BagSense-68CC', lastSeen: n.subtract(const Duration(minutes: 2))),
      NearbyDevice(name: 'BagSense-9A99', lastSeen: n.subtract(const Duration(minutes: 5))),
    ]);

    // Activity log (newest first) matching the History screen.
    final DateTime today0941 = DateTime(n.year, n.month, n.day, 9, 41);
    final DateTime yesterday1820 = DateTime(n.year, n.month, n.day - 1, 18, 20);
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
        note: 'EPC 8027…0009 · Elektronik',
      ),
      LogEntry(type: LogType.scan, time: yesterday1820, present: 6, total: 6, zipOpen: false),
    ]);
    _hasRound = true;
    _lastSync = today0941;
  }

  // ------------------------------------------------------------- actions
  void setLanguage(String lang) {
    if (_lang == lang) return;
    _lang = lang;
    _notify();
  }

  void setTourSeen(bool seen) {
    _tourSeen = seen;
    _notify();
  }

  void startTour() {
    _tourStep = 1;
    _notify();
  }

  void setTourStep(int? step) {
    _tourStep = step;
    if (step == null) _tourSeen = true;
    _notify();
  }

  void completeOnboarding() {
    _onboarded = true;
    _notify();
  }

  void setBtOff(bool off) {
    _btOff = off;
    _notify();
  }

  void setGpsGranted(bool granted) {
    _gpsGranted = granted;
    _notify();
  }

  void setLeftBehindAlert(bool on) {
    _leftBehindAlert = on;
    _notify();
  }

  void setWifiNetwork(String name) {
    _wifiNetwork = name;
    _notify();
  }

  /// First SCAN when disconnected: discover device, connect, read status.
  Future<void> connectBag() async {
    if (isConnected) {
      await refreshStatus();
      return;
    }
    _searching = true;
    _notify();
    await _service.scan();
    // Give the BLE stream a moment to deliver the discovered device event.
    if (!_devices.any((NearbyDevice d) => d.name == 'BagSense-68CC')) {
      await Future<void>.delayed(const Duration(milliseconds: 30));
    }
    _searching = false;
    _notify();
    await _service.connect();
    await refreshStatus();
    _notify();
  }

  /// SCAN when connected: ask the bag for one inventory round and wait for it.
  Future<void> requestScan() async {
    if (!isConnected) {
      return;
    }
    _inventoryBusy = true;
    _notify();
    final Completer<void> waiter = Completer<void>();
    _roundWaiter = waiter;
    await _service.requestInventory();
    try {
      await waiter.future.timeout(const Duration(seconds: 6));
    } catch (_) {
      // timeout keeps the UI alive if nothing arrives
    }
    if (!waiter.isCompleted) waiter.complete();
    _roundWaiter = null;
    _inventoryBusy = false;
    _notify();
  }

  Future<void> scanBag() async {
    if (!isConnected) {
      await connectBag();
      return;
    }
    await requestScan();
  }

  Future<void> disconnectBag() async {
    await _service.disconnect();
    _status = '';
    _notify();
  }

  Future<void> refreshStatus() async {
    try {
      _status = await _service.readStatus();
    } catch (_) {
      _status = '';
    }
    final List<String> f = _status.split(',');
    if (f.length >= 2) {
      _mockOn = f[1].trim() == 'm';
    }
    _notify();
  }

  Future<void> toggleMock(bool on) async {
    try {
      await _service.setMock(on: on);
    } catch (_) {
      // real firmware may reject; state is re-read below
    }
    await refreshStatus();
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
    _notify();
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
      unawaited(_service.setExpected(_items));
    }
    if (addToList) {
      final String targetId = listId ?? 'daily';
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
    _notify();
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
      );
    }
  }

  /// Removes an item from the catalogue, every packing list, and its saved
  /// last-seen location. Returns false if no item with that name exists.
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
    unawaited(_service.setExpected(_items));
    _notify();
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
    _notify();
    return l;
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
        _items.add(Item(
          id: 'list-${_clock().microsecondsSinceEpoch}',
          name: itemName,
          epc: '—',
          pocket: 'A',
          present: true,
          category: 'Lain-lain',
          lastSeen: _clock(),
        ));
        unawaited(_service.setExpected(_items));
      }
    }
    _lists[li] = l.copyWith(items: next, lastUsed: _clock());
    _notify();
  }

  void _trimLog() {
    if (_log.length > 40) {
      _log.removeRange(40, _log.length);
    }
  }

  // ------------------------------------------------------------- service events
  void _onConnectionState(BleConnectionState state) {
    _connectionState = state;
    _notify();
  }

  void _onDevice(String name) {
    final int i = _devices.indexWhere((NearbyDevice d) => d.name == name);
    final NearbyDevice next = NearbyDevice(name: name, lastSeen: _clock(), paired: isConnected);
    if (i >= 0) {
      _devices[i] = next;
    } else {
      _devices.insert(0, next);
    }
    _notify();
  }

  void _onRound(InventoryRound round) {
    final Map<String, bool> wasPresent = <String, bool>{
      for (final Item i in _items) i.name: i.present,
    };
    final Map<String, Item> byName = <String, Item>{for (final Item i in _items) i.name: i};
    for (final Item r in round.items) {
      final Item? old = byName[r.name];
      final Item merged = old == null
          ? r
          : old.copyWith(
              present: r.present,
              lastSeen: r.lastSeen ?? old.lastSeen,
              lastRssi: r.lastRssi ?? old.lastRssi,
              pocket: old.pocket,
              category: old.category,
            );
      final int idx = _items.indexWhere((Item i) => i.name == r.name);
      if (idx >= 0) {
        _items[idx] = merged;
      } else {
        _items.add(merged);
      }
      // present -> missing: record the last-seen checkpoint (phone GPS).
      if (wasPresent[r.name] == true && !r.present) {
        _lastSeen[r.name] = LastSeenLocation(
          lat: 3.25264,
          lng: 101.73728,
          label: 'Depan KICT, IIUM · Gombak',
          shortLabel: 'KICT',
          time: round.timestamp,
          accuracyM: 15,
          reasonSeconds: 15,
          distanceKm: 1.2,
        );
        _log.insert(
          0,
          LogEntry(type: LogType.missing, time: round.timestamp, itemName: r.name, pocket: merged.pocket),
        );
      }
    }
    _hasRound = true;
    _lastSync = round.timestamp;
    final Item? firstMissing = _items.where((Item i) => !i.present).toList().isEmpty
        ? null
        : _items.firstWhere((Item i) => !i.present);
    _log.insert(
      0,
      LogEntry(
        type: LogType.scan,
        time: round.timestamp,
        present: _items.where((Item i) => i.present).length,
        total: _items.length,
        zipOpen: true,
        itemName: firstMissing?.name,
        pocket: firstMissing?.pocket,
      ),
    );
    _trimLog();
    if (_roundWaiter != null && !_roundWaiter!.isCompleted) {
      _roundWaiter!.complete();
    }
    _notify();
  }

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_connectionSubscription.cancel());
    unawaited(_deviceSubscription.cancel());
    unawaited(_roundSubscription.cancel());
    unawaited(_service.dispose());
    super.dispose();
  }
}
