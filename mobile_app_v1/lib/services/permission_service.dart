import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import 'platform_info.dart';

/// Permissions the app asks Android for.
enum AppPerm { nearby, location, camera, notifications }

/// Normalised permission state (independent of the plugin's own enum).
enum PermStatus { notAsked, granted, limited, denied, permanentlyDenied }

/// Platform permission layer.
///
/// * [RealPermissionService] — Android: `permission_handler` + the BLE adapter.
/// * [SimulatedPermissionService] — Windows/web/tests/simulator: no OS dialog.
///
/// The UI never calls the plugin directly; it reads the status stored in
/// `AppState`, which is re-queried after every request and on app resume.
abstract class PermissionService {
  bool get isSimulated;

  Future<PermStatus> status(AppPerm perm);

  Future<PermStatus> request(AppPerm perm);

  Future<bool> bluetoothAdapterOn();

  Future<void> openSettings();

  /// Opens the system Bluetooth-enable prompt (Android), else app settings.
  Future<void> turnOnBluetooth();

  /// Simulator only: pretend the Bluetooth adapter is off (for the 0d demo).
  Future<void> simulateAdapterOff(bool off) async {}
}

/// Real Android implementation.
class RealPermissionService implements PermissionService {
  @override
  bool get isSimulated => false;

  PermStatus _map(ph.PermissionStatus s) {
    switch (s) {
      case ph.PermissionStatus.granted:
        return PermStatus.granted;
      case ph.PermissionStatus.limited:
        return PermStatus.limited;
      case ph.PermissionStatus.permanentlyDenied:
        return PermStatus.permanentlyDenied;
      case ph.PermissionStatus.denied:
        return PermStatus.denied;
      default:
        return PermStatus.notAsked;
    }
  }

  PermStatus _combine(List<PermStatus> parts) {
    if (parts.every((PermStatus p) => p == PermStatus.granted || p == PermStatus.limited)) {
      return parts.contains(PermStatus.limited) ? PermStatus.limited : PermStatus.granted;
    }
    if (parts.any((PermStatus p) => p == PermStatus.permanentlyDenied)) {
      return PermStatus.permanentlyDenied;
    }
    if (parts.any((PermStatus p) => p == PermStatus.denied)) {
      return PermStatus.denied;
    }
    return PermStatus.notAsked;
  }

  @override
  Future<PermStatus> status(AppPerm perm) async {
    try {
      switch (perm) {
        case AppPerm.nearby:
          // Android 12+: BLUETOOTH_SCAN + BLUETOOTH_CONNECT.
          final ph.PermissionStatus scan = await ph.Permission.bluetoothScan.status;
          final ph.PermissionStatus conn = await ph.Permission.bluetoothConnect.status;
          return _combine(<PermStatus>[_map(scan), _map(conn)]);
        case AppPerm.location:
          return _map(await ph.Permission.locationWhenInUse.status);
        case AppPerm.camera:
          return _map(await ph.Permission.camera.status);
        case AppPerm.notifications:
          return _map(await ph.Permission.notification.status);
      }
    } catch (_) {
      return PermStatus.notAsked;
    }
  }

  @override
  Future<PermStatus> request(AppPerm perm) async {
    try {
      switch (perm) {
        case AppPerm.nearby:
          final Map<ph.Permission, ph.PermissionStatus> r =
              await <ph.Permission>[ph.Permission.bluetoothScan, ph.Permission.bluetoothConnect].request();
          return _combine(r.values.map(_map).toList());
        case AppPerm.location:
          return _map(await ph.Permission.locationWhenInUse.request());
        case AppPerm.camera:
          return _map(await ph.Permission.camera.request());
        case AppPerm.notifications:
          return _map(await ph.Permission.notification.request());
      }
    } catch (_) {
      return PermStatus.notAsked;
    }
  }

  @override
  Future<bool> bluetoothAdapterOn() async {
    try {
      final BluetoothAdapterState s =
          await FlutterBluePlus.adapterState.first.timeout(const Duration(seconds: 2));
      return s == BluetoothAdapterState.on;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> openSettings() async {
    try {
      await ph.openAppSettings();
    } catch (_) {
      // ignore
    }
  }

  @override
  Future<void> turnOnBluetooth() async {
    try {
      await FlutterBluePlus.turnOn();
    } catch (_) {
      await openSettings();
    }
  }

  @override
  Future<void> simulateAdapterOff(bool off) async {
    // Only meaningful in simulator mode.
  }
}

/// Simulated implementation used on Windows/web, in tests and in simulator
/// mode. Simulator mode does not require Nearby devices.
class SimulatedPermissionService implements PermissionService {
  SimulatedPermissionService({
    Map<AppPerm, PermStatus>? initial,
    bool adapterOn = true,
  }) : _status = <AppPerm, PermStatus>{
          AppPerm.nearby: PermStatus.granted,
          AppPerm.location: PermStatus.notAsked,
          AppPerm.camera: PermStatus.notAsked,
          AppPerm.notifications: PermStatus.notAsked,
          ...?initial,
        } {
    _adapterOn = adapterOn;
  }

  final Map<AppPerm, PermStatus> _status;
  bool _adapterOn = true;
  bool settingsOpened = false;

  /// Test/demo hook: set a status directly.
  void debugSet(AppPerm perm, PermStatus status) => _status[perm] = status;

  @override
  bool get isSimulated => true;

  @override
  Future<PermStatus> status(AppPerm perm) async => _status[perm] ?? PermStatus.notAsked;

  @override
  Future<PermStatus> request(AppPerm perm) async {
    // Simulator mode: Nearby devices are not required, so never blocked.
    if (perm == AppPerm.nearby) {
      _status[perm] = PermStatus.granted;
      return PermStatus.granted;
    }
    _status[perm] = PermStatus.granted;
    return PermStatus.granted;
  }

  @override
  Future<bool> bluetoothAdapterOn() async => _adapterOn;

  @override
  Future<void> openSettings() async {
    settingsOpened = true;
  }

  @override
  Future<void> turnOnBluetooth() async {
    _adapterOn = true;
  }

  @override
  Future<void> simulateAdapterOff(bool off) async {
    _adapterOn = !off;
  }
}

/// `--dart-define=PERMS_MOCK=true` forces the simulator even on Android.
const bool kForceMockPerms = bool.fromEnvironment('PERMS_MOCK', defaultValue: false);

/// Android → real; Windows/web/tests → simulated.
PermissionService createPermissionService() {
  if (kForceMockPerms || kIsWeb || !isAndroidOs) {
    return SimulatedPermissionService();
  }
  return RealPermissionService();
}
