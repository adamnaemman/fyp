import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n.dart';
import '../models/bagsense_models.dart';
import '../models/inventory_round.dart';
import '../models/item.dart';
import '../services/ble_service.dart';
import '../services/ble_service_factory.dart';

export '../models/bagsense_models.dart';

/// Single source of truth for the v5 UI: items, lists, language, last-seen
/// locations, activity log and the BLE session.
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

  static const List<String> kPockets = <String>['A', 'B', 'C'];

  final List<String> _devices = <String>[];
  final List<Item> _items = <Item>[];
  final List<PackingList> _lists = <PackingList>[];
  final List<LogEntry> _log = <LogEntry>[];
  final Map<String, LastSeenLocation> _lastSeen = <String, LastSeenLocation>{};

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
  Completer<void>? _roundWaiter;

  // ------------------------------------------------------------- getters
  String get lang => _lang;
  bool get tourSeen => _tourSeen;
  BleConnectionState get connectionState => _connectionState;
  bool get isConnected => _connectionState == BleConnectionState.connected;
  bool get isSearching => _searching;
  bool get inventoryBusy => _inventoryBusy;
  bool get hasRound => _hasRound;
  DateTime? get lastSync => _lastSync;
  String get status => _status;
  bool get mockOn => _mockOn;
  DateTime get now => _clock();

  List<String> get devices => List<String>.unmodifiable(_devices);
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

  LastSeenLocation? lastSeenFor(String name) => _lastSeen[name];
  Map<String, LastSeenLocation> get allLastSeen => Map<String, LastSeenLocation>.unmodifiable(_lastSeen);

  PackingList? listById(String id) {
    for (final PackingList l in _lists) {
      if (l.id == id) return l;
    }
    return null;
  }

  String t(String key, {Map<String, String>? args}) => L.t(key, _lang, args: args);

  String timeLabel(DateTime time) => L.timeLabel(time, _lang, now: _clock());

  String listTitle(PackingList l) => l.key != null ? t(l.key!) : l.name;

  Item? itemByName(String name) {
    for (final Item i in _items) {
      if (i.name == name) return i;
    }
    return null;
  }

  // ------------------------------------------------------------- seeding
  void _seedData() {
    final DateTime n = _clock();
    final DateTime readAt = DateTime(n.year, n.month, n.day, 8, 12);
    const List<List<Object>> seeds = <List<Object>>[
      <Object>['1', 'Wallet', 'A', 'Lain-lain', true, -41, 'E2806A96 0000 8027 FFFF 0004'],
      <Object>['2', 'Keys', 'A', 'Lain-lain', true, -52, 'E2806A96 0000 8027 FFFF 0005'],
      <Object>['3', 'Phone', 'B', 'Elektronik', true, -58, 'E2806A96 0000 8027 FFFF 0006'],
      <Object>['4', 'Water bottle', 'B', 'Makanan/Minuman', true, -63, 'E2806A96 0000 8027 FFFF 0007'],
      <Object>['5', 'Notebook', 'C', 'Buku', true, -66, 'E2806A96 0000 8027 FFFF 0008'],
      <Object>['6', 'Charger', 'C', 'Elektronik', false, -41, 'E2806A96 0000 8027 FFFF 0009'],
    ];
    for (final List<Object> s in seeds) {
      _items.add(Item(
        id: s[0] as String,
        name: s[1] as String,
        pocket: s[2] as String,
        category: s[3] as String,
        present: s[4] as bool,
        lastRssi: s[5] as int,
        lastSeen: readAt,
        epc: s[6] as String,
      ));
    }
    _lastSeen['Charger'] = LastSeenLocation(
      lat: 3.25264,
      lng: 101.73728,
      label: 'Depan KICT, IIUM · Gombak',
      time: DateTime(n.year, n.month, n.day, 10, 2),
      accuracyM: 15,
    );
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
        lastUsed: DateTime(n.year, n.month, n.day - 1, 18, 30),
      ),
      PackingList(
        id: 'trip',
        key: 'lists.trip',
        name: 'Perjalanan',
        items: <String>['Wallet', 'Keys', 'Phone', 'Water bottle', 'Notebook'],
        lastUsed: DateTime(n.year, n.month, 2, 14, 20),
      ),
    ]);
    _log.add(LogEntry(
      type: LogType.scan,
      time: readAt,
      present: 5,
      total: 6,
    ));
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

  /// First SCAN when disconnected: discover device, connect, read status.
  Future<void> connectBag() async {
    if (isConnected) {
      await refreshStatus();
      return;
    }
    _devices.clear();
    _searching = true;
    _notify();
    await _service.scan();
    // Give the BLE stream a moment to deliver the discovered device event.
    if (_devices.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 30));
    }
    _searching = false;
    _notify();
    if (_devices.isEmpty) return;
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
    _items[idx] = item.copyWith(pocket: pocket);
    _log.insert(0, LogEntry(type: LogType.pocket, time: _clock(), itemName: itemName));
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
  }) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final DateTime at = _clock();
    Item? item = itemByName(trimmed);
    if (item == null) {
      item = Item(
        id: 'manual-${at.microsecondsSinceEpoch}',
        name: trimmed,
        epc: '—',
        pocket: pocket,
        present: true,
        category: category,
        lastSeen: at,
      );
      _items.add(item);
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
    _log.insert(0, LogEntry(type: LogType.added, time: at, itemName: trimmed));
    _trimLog();
    _notify();
    return item;
  }

  /// Removes an item from the catalogue, every packing list, and its saved
  /// last-seen location. Returns false if no item with that name exists.
  bool removeItem(String name) {
    final int idx = _items.indexWhere((Item i) => i.name == name);
    if (idx < 0) return false;
    _items.removeAt(idx);
    _lastSeen.remove(name);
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
    if (_log.length > 30) {
      _log.removeRange(30, _log.length);
    }
  }

  // ------------------------------------------------------------- service events
  void _onConnectionState(BleConnectionState state) {
    _connectionState = state;
    _notify();
  }

  void _onDevice(String name) {
    if (!_devices.contains(name)) {
      _devices.add(name);
      _notify();
    }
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
          time: round.timestamp,
          accuracyM: 15,
        );
        _log.insert(0, LogEntry(type: LogType.missing, time: round.timestamp, itemName: r.name));
      }
    }
    _hasRound = true;
    _lastSync = round.timestamp;
    _log.insert(
      0,
      LogEntry(
        type: LogType.scan,
        time: round.timestamp,
        present: _items.where((Item i) => i.present).length,
        total: _items.length,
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
