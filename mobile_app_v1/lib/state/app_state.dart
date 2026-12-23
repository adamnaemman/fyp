import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/bag_repository.dart';
import '../data/registry_seed.dart';
import '../l10n.dart';
import '../models/bagsense_models.dart';
import '../models/inventory_round.dart';
import '../models/item.dart';
import '../services/app_prefs.dart';
import '../services/ble_service.dart';
import '../services/ble_service_factory.dart';
import '../services/flutter_blue_plus_ble_service.dart';
import '../services/location_service.dart';
import '../services/mock_ble_service.dart';
import '../services/notification_service.dart';
import '../services/permission_service.dart';
import '../services/suggestion_service.dart';

export '../models/bagsense_models.dart';

/// App version shown on the Settings screen (kept in sync with pubspec.yaml).
const String kAppVersion = '1.4.0';

/// Single state layer for the UI: language, onboarding, permissions, BLE
/// connection and GPS checkpoints. All item / list / round / log / last-seen
/// data lives in [BagRepository] (one data layer, seed from the registry CSV).
class AppState extends ChangeNotifier {
  AppState({
    BleService? service,
    DateTime Function()? clock,
    PermissionService? permissions,
    LocationService? location,
    BagRepository? repository,
    NotificationService? notifications,
    AppPrefs? prefs,
    this.urlOpener,
    String registryCsv = kRegistrySeedCsv,
  })  : _service = service ?? createBleService(),
        _clock = clock ?? DateTime.now,
        _permissions = permissions ?? createPermissionService(),
        _notifications = notifications ?? createNotificationService(),
        _prefs = prefs ?? AppPrefs.memory(),
        repo = repository ?? BagRepository(clock: clock) {
    _onboarded = _prefs.onboardingDone;
    _location = location ??
        (_permissions.isSimulated
            ? const SimulatedLocationService()
            : const GeolocatorLocationService());
    _connectionSubscription = _service.connectionState.listen(_onConnectionState);
    _deviceSubscription = _service.discoveredDevices.listen(_onDevice);
    _roundSubscription = _service.rounds.listen(_onRound);
    repo.seed(now: _clock(), registryCsv: registryCsv);
    unawaited(_service.setExpected(repo.items));
    unawaited(refreshPermissions());
  }

  BleService _service;
  final DateTime Function() _clock;
  final PermissionService _permissions;
  final NotificationService _notifications;
  final AppPrefs _prefs;
  /// Test hook: replaces the platform URL launcher.
  final Future<bool> Function(Uri uri)? urlOpener;
  late final LocationService _location;

  /// The single data layer (items, lists, rounds, readings, last-seen, log).
  final BagRepository repo;

  late StreamSubscription<BleConnectionState> _connectionSubscription;
  late StreamSubscription<String> _deviceSubscription;
  late StreamSubscription<InventoryRound> _roundSubscription;

  static const List<String> kCategories = <String>[
    'Elektronik',
    'Dokumen',
    'Buku',
    'Pakaian',
    'Makanan/Minuman',
    'Lain-lain',
  ];

  static const List<String> kTopCategories = <String>['Elektronik', 'Dokumen', 'Buku'];
  static const List<String> kPockets = <String>['A', 'B', 'C'];
  static const List<String> kSizes = <String>['Kecil', 'Sederhana', 'Besar'];
  static const List<int> kColors = <int>[
    0xFFE8502F,
    0xFFE58AA0,
    0xFF4F7B3A,
    0xFFF2A97A,
    0xFF8A6A55,
    0xFF3A1F0F,
  ];

  BleConnectionState _connectionState = BleConnectionState.disconnected;
  bool _mockOn = false;
  bool _disposed = false;
  bool _searching = false;
  bool _inventoryBusy = false;
  String _lang = L.en;
  bool _tourSeen = false;
  int? _tourStep;
  bool _onboarded = false;
  final Map<AppPerm, PermStatus> _permStatus = <AppPerm, PermStatus>{
    for (final AppPerm p in AppPerm.values) p: PermStatus.notAsked,
  };
  bool _btAdapterOn = true;
  bool _locationUnavailable = false;
  bool _leftBehindAlert = true;
  String _wifiNetwork = 'KICT-Guest';
  /// The ONE variable holding the device the user tapped (e.g. BagSense-9A99)
  /// or, when nothing was selected, the device the last scan actually found.
  String? _selectedDevice;
  Completer<void>? _roundWaiter;
  bool _nearbyBusy = false;
  bool _refreshingNearby = false;
  bool _introRequested = false;

  // ------------------------------------------------------------- getters
  String get lang => _lang;
  bool get tourSeen => _tourSeen;
  int? get tourStep => _tourStep;
  bool get onboarded => _onboarded;
  bool get permissionsSimulated => _permissions.isSimulated;

  /// Simulator (mock BLE) mode does not require Nearby devices.
  bool get isSimulatorMode => _service is MockBleService;
  bool get requiresNearby => !isSimulatorMode && !_permissions.isSimulated;

  PermStatus permStatusFor(AppPerm perm) {
    if (perm == AppPerm.nearby && !requiresNearby) return PermStatus.granted;
    return _permStatus[perm] ?? PermStatus.notAsked;
  }

  bool permGranted(AppPerm perm) {
    final PermStatus s = permStatusFor(perm);
    return s == PermStatus.granted || s == PermStatus.limited;
  }

  bool get nearbyGranted => permGranted(AppPerm.nearby);
  bool get gpsGranted => permGranted(AppPerm.location);
  bool get locationApproximate => permStatusFor(AppPerm.location) == PermStatus.limited;
  bool get cameraGranted => permGranted(AppPerm.camera);

  bool get btAdapterOn => _btAdapterOn;
  bool get btOff => !_btAdapterOn;
  bool get locationUnavailable => _locationUnavailable;
  bool get leftBehindAlert => _leftBehindAlert;
  String get wifiNetwork => _wifiNetwork;
  BleConnectionState get connectionState => _connectionState;
  bool get isConnected => _connectionState == BleConnectionState.connected;
  bool get isSearching => _searching;
  bool get inventoryBusy => _inventoryBusy;
  bool get hasRound => repo.hasRound;
  DateTime? get lastSync => repo.lastSync;
  bool get mockOn => _mockOn;
  DateTime get now => _clock();
  String? get selectedDevice => _selectedDevice;
  String get connectedDeviceName => _selectedDevice ?? 'BagSense';

  /// The bag whose data every screen shows: the tapped/connected device, or
  /// the default bag (existing data lives there) when nothing is selected.
  String get selectedBagId => _selectedDevice ?? kDefaultBagId;

  /// Custom label for a bag (null = show the id only).
  String? bagLabel(String bagId) => _prefs.bagLabel(bagId);

  /// "Trip bag (BagSense-9A99)" style heading part: label when set.
  String bagTitle(String bagId) => _prefs.bagLabel(bagId) ?? bagId;

  /// Nearby bags list (forgotten bags hidden).
  List<NearbyDevice> get nearbyBags {
    final Set<String> hidden = _prefs.forgottenBags.toSet();
    return repo.nearbyDevices.where((NearbyDevice d) => !hidden.contains(d.name)).toList(growable: false);
  }

  bool get nearbyBusy => _nearbyBusy;

  /// True while the "Show intro again" onboarding was requested from Settings.
  bool get introRequested => _introRequested;

  /// F9 — local suggestions for the Add item screen (bag-scoped history).
  SuggestionResult get suggestions => suggestionsFor(null);

  /// Same as [suggestions] but excluding the items of a specific list (the
  /// list the new item is being added to); null = the active list.
  SuggestionResult suggestionsFor(String? listId) {
    final PackingList? target = listId == null ? activeList : listById(listId);
    return SuggestionService.instance.suggest(
      items: repo.items,
      lists: repo.lists,
      rounds: repo.rounds,
      log: repo.log,
      currentListItems: (target?.items ?? const <String>[]).toSet(),
      dismissed: _prefs.dismissedSuggestions.toSet(),
      now: _clock(),
    );
  }

  /// Persisted "GOT IT" for the Assistant AI-service notice.
  bool get assistantNoticeSeen => _prefs.assistantNoticeSeen;

  List<NearbyDevice> get nearbyDevices => repo.nearbyDevices;
  List<String> get devices => repo.nearbyDevices.map((NearbyDevice d) => d.name).toList(growable: false);
  List<Item> get items => repo.items;
  List<PackingList> get lists => repo.lists;
  List<LogEntry> get log => repo.log;
  List<InventoryRound> get rounds => repo.rounds;

  int get totalCount => repo.totalCount;
  int get presentCount => repo.presentCount;
  List<Item> get missingItems => repo.missingItems;
  bool get hasMissing => repo.hasMissing;
  List<Item> get signalItems => repo.signalItems;
  List<Item> get itemsWithReading => repo.itemsWithReading;

  /// Find tab (single shared status) -------------------------------------
  /// Items the latest scan detected, strongest signal first.
  List<Item> get detectedItems => repo.detectedItems;

  /// Strongest detected tag, or null when nothing was detected.
  Item? get strongestDetected {
    final List<Item> detected = repo.detectedItems;
    return detected.isEmpty ? null : detected.first;
  }

  /// Signal reading shown on Find screens. A missing tag has no reading, even
  /// when an old RSSI is still stored on the item.
  int? findRssi(Item item) => item.present ? item.lastRssi : null;

  /// Find → Scan again. Returns false when the bag is not connected (nothing
  /// was requested); true when a scan was requested.
  Future<bool> requestFindScan() async {
    if (inventoryBusy) return true;
    if (!isConnected) return false;
    await requestScan();
    return true;
  }

  /// Last scan time shared by every Find screen (same as the Bag tab).
  DateTime? get findLastScan => lastSync;
  bool get findHasScan => hasRound;
  bool get findScanning => inventoryBusy;
  List<Item> itemsInPocket(String pocket) => repo.itemsInPocket(pocket);
  int pocketUpdateMinute(String pocket) => repo.pocketUpdateMinute(pocket);
  LastSeenLocation? lastSeenFor(String name) => repo.lastSeenFor(name);
  Map<String, LastSeenLocation> get allLastSeen => repo.allLastSeen;
  List<PocketMove> pocketHistoryFor(String name) => repo.pocketHistoryFor(name);
  PackingList? listById(String id) => repo.listById(id);
  PackingList get dailyList => repo.dailyList;
  PackingList? get activeList => repo.activeList;
  Item? itemByName(String name) => repo.itemByName(name);
  Map<String, int> listCategoryCounts(PackingList list) => repo.listCategoryCounts(list);
  List<Item> itemsOfList(PackingList list) => repo.itemsOfList(list);

  /// The demo foreign tag shown on "5d · Tag asing".
  bool get hasForeignTag => _foreignTagSeen;
  bool _foreignTagSeen = false;
  String? _detectedForeignEpc;
  String get foreignEpc => _detectedForeignEpc ?? 'E2806A96 0000 9027 FFFF 0099';
  int get foreignReads => 3;
  int get foreignRssi => -58;
  DateTime get foreignSeen => DateTime(now.year, now.month, now.day, 9, 44);

  String t(String key, {Map<String, String>? args}) => L.t(key, _lang, args: args);
  String timeLabel(DateTime time) => L.timeLabel(time, _lang, now: _clock());

  String listTitle(PackingList l) {
    if (l.key != null && L.has(l.key!)) return t(l.key!);
    return l.name;
  }

  String listShortTitle(PackingList l) {
    if (l.key != null && L.has('${l.key!}.short')) return t('${l.key!}.short');
    return l.name;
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

  /// Marks onboarding done and persists it (first-launch flag).
  void completeOnboarding() {
    _onboarded = true;
    _introRequested = false;
    unawaited(_prefs.setOnboardingDone());
    _notify();
  }

  /// Settings → "Show intro again": the root gate re-opens the onboarding
  /// slider once (the saved flag itself stays true).
  void requestIntro() {
    _introRequested = true;
    _notify();
  }

  /// Called by the root gate once the intro was shown again.
  void clearIntroRequest() {
    if (!_introRequested) return;
    _introRequested = false;
    _notify();
  }

  Future<void> dismissSuggestion(String name) async {
    await _prefs.dismissSuggestion(name);
    _notify();
  }

  Future<void> renameBag(String bagId, String label) async {
    await _prefs.setBagLabel(bagId, label);
    _notify();
  }

  /// Long-press → Forget: hides the bag from the nearby list and forgets its
  /// label. If it was the selected bag, the default bag is shown again.
  Future<void> forgetBag(String bagId) async {
    await _prefs.forgetBag(bagId);
    repo.removeDevice(bagId);
    if (_selectedDevice == bagId) {
      _selectedDevice = null;
      repo.selectBag(kDefaultBagId);
    }
    _notify();
  }

  /// Re-runs discovery: simulator re-evaluates the seeded bags; real BLE does
  /// a short scan (5 s). Updates every nearby row (in range / last seen X ago)
  /// and NEVER connects or changes the selected bag.
  Future<void> refreshNearby() async {
    if (_nearbyBusy) return;
    _nearbyBusy = true;
    _notify();
    _refreshingNearby = true;
    try {
      if (isSimulatorMode) {
        await Future<void>.delayed(const Duration(milliseconds: 600));
        repo.refreshNearbySimulator(_clock());
      } else {
        final Set<String> found = <String>{};
        final StreamSubscription<String> sub =
            _service.discoveredDevices.listen((String name) => found.add(name));
        try {
          await _service.scan().timeout(const Duration(seconds: 5));
        } catch (_) {
          // timeout: use whatever was discovered
        }
        await sub.cancel();
        repo.applyNearbyScan(found, _clock());
      }
    } finally {
      _refreshingNearby = false;
      _nearbyBusy = false;
      _notify();
    }
  }

  void dismissAssistantNotice() {
    unawaited(_prefs.setAssistantNoticeSeen());
    _notify();
  }

  void setLeftBehindAlert(bool on) {
    _leftBehindAlert = on;
    _notify();
    if (on && !permGranted(AppPerm.notifications)) {
      unawaited(requestPermission(AppPerm.notifications));
    }
  }

  void setWifiNetwork(String name) {
    _wifiNetwork = name;
    _notify();
  }

  // ------------------------------------------------------------- permissions
  Future<void> refreshPermissions() async {
    for (final AppPerm p in AppPerm.values) {
      _permStatus[p] = await _permissions.status(p);
    }
    _btAdapterOn = await _permissions.bluetoothAdapterOn();
    _notify();
  }

  Future<PermStatus> requestPermission(AppPerm perm) async {
    if (perm == AppPerm.nearby && !requiresNearby) {
      _permStatus[perm] = PermStatus.granted;
      _notify();
      return PermStatus.granted;
    }
    final PermStatus next = await _permissions.request(perm);
    _permStatus[perm] = next;
    _notify();
    return next;
  }

  Future<void> requestNearbyAndLocation() async {
    if (requiresNearby) await requestPermission(AppPerm.nearby);
    await requestPermission(AppPerm.location);
    await refreshBluetoothAdapter();
  }

  Future<void> refreshBluetoothAdapter() async {
    _btAdapterOn = await _permissions.bluetoothAdapterOn();
    _notify();
  }

  Future<void> turnOnBluetooth() async {
    await _permissions.turnOnBluetooth();
    await refreshBluetoothAdapter();
  }

  Future<void> openSystemSettings() => _permissions.openSettings();

  Future<void> simulateBtOff(bool off) async {
    await _permissions.simulateAdapterOff(off);
    await refreshBluetoothAdapter();
  }

  // ------------------------------------------------------------- app mode / maps / export
  /// Settings → mode switch: simulator (MockBleService) or real BLE.
  void setSimulatorMode(bool simulator) {
    if (isSimulatorMode == simulator) return;
    unawaited(_connectionSubscription.cancel());
    unawaited(_deviceSubscription.cancel());
    unawaited(_roundSubscription.cancel());
    unawaited(_service.dispose());
    _service = simulator ? MockBleService() : FlutterBluePlusBleService();
    _connectionSubscription = _service.connectionState.listen(_onConnectionState);
    _deviceSubscription = _service.discoveredDevices.listen(_onDevice);
    _roundSubscription = _service.rounds.listen(_onRound);
    _connectionState = BleConnectionState.disconnected;
    unawaited(refreshPermissions());
    _notify();
  }

  /// Opens a URL in an external app (Google Maps). Injectable for tests.
  Future<bool> openUrl(Uri uri) async {
    try {
      final Future<bool> Function(Uri)? opener = urlOpener;
      if (opener != null) return await opener(uri);
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  Uri mapsUri(LastSeenLocation last) => Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=${last.lat.toStringAsFixed(5)},${last.lng.toStringAsFixed(5)}',
      );

  /// CSV / JSON export of the repository (Settings → Export data).
  String exportCsv() => repo.exportCsv();
  String exportJson() => repo.exportJson();

  // ------------------------------------------------------------- BLE / scan
  /// Connects to [deviceId] when the user tapped a known bag. Passing null
  /// (SCAN FOR BAGSENSE with nothing selected) scans for any BagSense bag and
  /// connects to whatever the scan discovers; that name becomes [selectedDevice].
  Future<void> connectBag({String? deviceId}) async {
    if (isConnected) {
      await refreshStatus();
      return;
    }
    _selectedDevice = deviceId;
    _searching = true;
    _notify();
    await _service.scan();
    // For scan-any, _onDevice filled _selectedDevice with the found device;
    // for an explicit tap it kept the tapped id.
    final String? target = _selectedDevice;
    // Every screen now reads the tapped bag's own data.
    if (target != null) repo.selectBag(target);
    _searching = false;
    _notify();
    await _service.connect(deviceId: target);
    await refreshStatus();
    _notify();
  }

  Future<void> requestScan() async {
    if (!isConnected) return;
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
    _notify();
  }

  Future<void> refreshStatus() async {
    try {
      _mockOn = await _service.readStatus() != '';
    } catch (_) {
      _mockOn = false;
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

  // ------------------------------------------------------------- mutations
  void changePocket(String itemName, String pocket) {
    repo.changePocket(itemName, pocket);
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
    final Item? item = repo.addItem(
      name: name,
      category: category,
      pocket: pocket,
      listId: listId,
      addToList: addToList,
      description: description,
      size: size,
      color: color,
      epc: epc,
      listNote: listNote,
    );
    if (item != null) {
      unawaited(_service.setExpected(repo.items));
      _notify();
    }
    return item;
  }

  void addDrafts(List<ItemDraft> drafts, {String? listId}) {
    repo.addDrafts(drafts, listId: listId);
    unawaited(_service.setExpected(repo.items));
    _notify();
  }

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
    final bool ok = repo.updateItem(
      currentName,
      name: name,
      category: category,
      pocket: pocket,
      description: description,
      size: size,
      color: color,
      epc: epc,
    );
    if (ok) {
      unawaited(_service.setExpected(repo.items));
      _notify();
    }
    return ok;
  }

  bool removeItem(String name) {
    final bool ok = repo.removeItem(name);
    if (ok) {
      unawaited(_service.setExpected(repo.items));
      _notify();
    }
    return ok;
  }

  PackingList addList(String name) {
    final PackingList l = repo.addList(name);
    _notify();
    return l;
  }

  void toggleListItem(String listId, String itemName) {
    repo.toggleListItem(listId, itemName);
    unawaited(_service.setExpected(repo.items));
    _notify();
  }

  /// Switches the active packing list (connected-state list switcher).
  void setActiveList(String id) {
    repo.setActiveList(id);
    _notify();
  }

  /// Settings → Delete my data: wipes the repository.
  void deleteAllData() {
    repo.clearAll();
    _locationUnavailable = false;
    _notify();
  }

  /// Demo scenarios (Settings): re-seed, all present, missing 2, foreign tag.
  void applyScenario(String id) {
    if (id == 'all_present') {
      repo.applyRound(InventoryRound(
        timestamp: _clock(),
        items: repo.items
            .map((Item i) => i.copyWith(present: true, lastRssi: i.lastRssi ?? -60))
            .toList(growable: false),
      ));
      _foreignTagSeen = false;
    } else {
      // 'missing_two' (4 of 6 present) or 'foreign_tag' — start from the seed.
      repo.seed(now: _clock());
      _foreignTagSeen = id == 'foreign_tag';
    }
    unawaited(_service.setExpected(repo.items));
    _notify();
  }

  void dismissForeignTag() {
    _foreignTagSeen = false;
    _detectedForeignEpc = null;
    _notify();
  }

  // ------------------------------------------------------------- service events
  void _onConnectionState(BleConnectionState state) {
    _connectionState = state;
    _notify();
  }

  void _onDevice(String name) {
    // Nearby refresh only updates the rows — it never selects or connects.
    if (_refreshingNearby) {
      repo.addDevice(name, _clock(), paired: isConnected, inRange: true);
      return;
    }
    // Scan-any: the first device discovered becomes the selection. A device
    // the user tapped explicitly is never overwritten by scan results.
    final bool wasNull = _selectedDevice == null;
    _selectedDevice ??= name;
    if (wasNull) repo.selectBag(name);
    repo.addDevice(name, _clock(), paired: isConnected, inRange: true);
    _notify();
  }

  void _onRound(InventoryRound round) {
    final List<Item> newlyMissing = repo.applyRound(round);
    for (final Item m in newlyMissing) {
      unawaited(_saveCheckpoint(m.name, round.timestamp));
    }
    if (newlyMissing.isNotEmpty && _leftBehindAlert) {
      unawaited(_notifications.showMissing(
        title: t('notif.title'),
        body: t('notif.body', args: <String, String>{
          'n': '${newlyMissing.length}',
          'names': newlyMissing.map((Item i) => i.name).join(', '),
        }),
      ));
    }
    _detectForeign(round);
    if (_roundWaiter != null && !_roundWaiter!.isCompleted) {
      _roundWaiter!.complete();
    }
    _notify();
  }

  static String _normEpc(String s) => s.toUpperCase().replaceAll(RegExp(r'\s+'), '');

  /// A reading whose EPC is not in the catalogue marks a foreign tag.
  void _detectForeign(InventoryRound round) {
    if (round.readings.isEmpty) return;
    final Set<String> known = repo.items.map((Item i) => _normEpc(i.epc)).toSet();
    for (final reading in round.readings) {
      if (reading.present && reading.epc.isNotEmpty && !known.contains(_normEpc(reading.epc))) {
        _foreignTagSeen = true;
        _detectedForeignEpc = reading.epc;
        return;
      }
    }
  }

  /// GPS checkpoint for a tag that just went missing. Uses the real phone
  /// location when location is granted; otherwise marks it unavailable.
  Future<void> _saveCheckpoint(String name, DateTime at) async {
    final PermStatus loc = permStatusFor(AppPerm.location);
    if (loc != PermStatus.granted && loc != PermStatus.limited) {
      _locationUnavailable = true;
      repo.setLastSeen(name, null);
      _notify();
      return;
    }
    final GeoFix? fix = await _location.current();
    if (fix == null) {
      _locationUnavailable = true;
      repo.setLastSeen(name, null);
      _notify();
      return;
    }
    _locationUnavailable = false;
    final bool approx = loc == PermStatus.limited || fix.accuracyM > 1000;
    repo.setLastSeen(
      name,
      LastSeenLocation(
        lat: fix.lat,
        lng: fix.lng,
        label: '${fix.lat.toStringAsFixed(5)}, ${fix.lng.toStringAsFixed(5)}',
        shortLabel: '±${fix.accuracyM.round()} m',
        time: at,
        accuracyM: fix.accuracyM.round(),
        approximate: approx,
        reasonSeconds: 0,
        distanceKm: 0,
      ),
    );
    _notify();
  }

  void _notify() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _connectionSubscription.cancel();
    _deviceSubscription.cancel();
    _roundSubscription.cancel();
    unawaited(_service.dispose());
    super.dispose();
  }
}
