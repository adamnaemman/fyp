import 'ble_service.dart';
import 'flutter_blue_plus_ble_service.dart';
import 'mock_ble_service.dart';

/// Lalai = mock. App mesti boleh dijalankan tanpa hardware (APP_SPEC.md).
///
/// Guna BLE sebenar:
/// `flutter run --dart-define=BLE_MOCK=false`
const bool kUseMockBle = bool.fromEnvironment('BLE_MOCK', defaultValue: true);

BleService createBleService() {
  if (kUseMockBle) {
    return MockBleService();
  }
  return FlutterBluePlusBleService();
}
