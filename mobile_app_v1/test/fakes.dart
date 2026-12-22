import 'dart:async';

import 'package:bagsense_app/models/inventory_round.dart';
import 'package:bagsense_app/models/item.dart';
import 'package:bagsense_app/services/ble_service.dart';
import 'package:bagsense_app/services/location_service.dart';
import 'package:bagsense_app/services/notification_service.dart';
import 'package:bagsense_app/services/permission_service.dart';

/// Minimal BLE service for tests: scripted inventory rounds, no timers.
class FakeBleService implements BleService {
  FakeBleService({List<InventoryRound>? rounds}) : script = <InventoryRound>[...?rounds];

  final List<InventoryRound> script;
  final StreamController<BleConnectionState> _conn = StreamController<BleConnectionState>.broadcast();
  final StreamController<InventoryRound> _roundsCtrl = StreamController<InventoryRound>.broadcast();
  final StreamController<String> _dev = StreamController<String>.broadcast();

  int scanCalls = 0;
  int connectCalls = 0;
  /// The deviceId passed to the last connect() call (null = scan-any).
  String? lastConnectDevice;
  int inventoryCalls = 0;
  int disconnectCalls = 0;

  @override
  Stream<BleConnectionState> get connectionState => _conn.stream;

  @override
  Stream<InventoryRound> get rounds => _roundsCtrl.stream;

  @override
  Stream<String> get discoveredDevices => _dev.stream;

  @override
  Future<void> scan() async {
    scanCalls++;
    _dev.add('BagSense-68CC');
  }

  @override
  Future<void> connect({String? deviceId}) async {
    connectCalls++;
    lastConnectDevice = deviceId;
    _conn.add(BleConnectionState.connected);
  }

  @override
  Future<void> requestInventory() async {
    inventoryCalls++;
    if (script.isNotEmpty) {
      _roundsCtrl.add(script.removeAt(0));
    }
  }

  @override
  Future<void> disconnect() async {
    disconnectCalls++;
    _conn.add(BleConnectionState.disconnected);
  }

  @override
  Future<List<InventoryRound>> loadHistory() async => const <InventoryRound>[];

  @override
  Future<void> dispose() async {
    await _conn.close();
    await _roundsCtrl.close();
    await _dev.close();
  }

  @override
  Future<void> setExpected(List<Item> items) async {}

  @override
  Future<String> readStatus() async => '';

  @override
  Future<void> setMock({required bool on}) async {}

  @override
  Future<void> resetCounters() async {}
}

/// Controllable permission service. `isSimulated: false` represents real
/// Android mode so `AppState.requiresNearby` is true with a non-mock BLE.
class FakePermissionService implements PermissionService {
  FakePermissionService({
    Map<AppPerm, PermStatus>? statuses,
    this.isSimulated = false,
    this.adapterOn = true,
  }) : statuses = <AppPerm, PermStatus>{
          for (final AppPerm p in AppPerm.values) p: PermStatus.notAsked,
          ...?statuses,
        };

  @override
  bool isSimulated;

  final Map<AppPerm, PermStatus> statuses;
  final Map<AppPerm, List<PermStatus>> queue = <AppPerm, List<PermStatus>>{};
  final List<AppPerm> requests = <AppPerm>[];

  bool adapterOn;
  bool settingsOpened = false;
  bool turnOnCalled = false;

  @override
  Future<PermStatus> status(AppPerm perm) async => statuses[perm]!;

  @override
  Future<PermStatus> request(AppPerm perm) async {
    requests.add(perm);
    final List<PermStatus>? q = queue[perm];
    final PermStatus next = (q != null && q.isNotEmpty) ? q.removeAt(0) : statuses[perm]!;
    statuses[perm] = next;
    return next;
  }

  @override
  Future<bool> bluetoothAdapterOn() async => adapterOn;

  @override
  Future<void> openSettings() async {
    settingsOpened = true;
  }

  @override
  Future<void> turnOnBluetooth() async {
    turnOnCalled = true;
    adapterOn = true;
  }

  @override
  Future<void> simulateAdapterOff(bool off) async {
    adapterOn = !off;
  }
}

class FakeNotificationService implements NotificationService {
  final List<Map<String, String>> shown = <Map<String, String>>[];

  @override
  Future<void> showMissing({required String title, required String body}) async {
    shown.add(<String, String>{'title': title, 'body': body});
  }
}

class FakeLocationService implements LocationService {
  FakeLocationService({this.fix = const GeoFix(lat: 3.11, lng: 101.22, accuracyM: 12)});

  GeoFix? fix;
  int calls = 0;

  @override
  Future<GeoFix?> current() async {
    calls++;
    return fix;
  }
}
