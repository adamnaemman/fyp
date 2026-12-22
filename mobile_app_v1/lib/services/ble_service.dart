import '../models/inventory_round.dart';
import '../models/item.dart';

/// Keadaan sambungan antara app dan beg.
enum BleConnectionState { disconnected, scanning, connecting, connected }

/// Kontrak minimum antara app dan beg.
///
/// App tidak tahu sama ada ia bercakap dengan beg sebenar atau mock.
abstract class BleService {
  Stream<BleConnectionState> get connectionState;

  Stream<InventoryRound> get rounds;

  Stream<String> get discoveredDevices;

  Future<void> scan();

  /// Connect to the bag. [deviceId] is the advertised name the user tapped
  /// (e.g. `BagSense-9A99`); null means "whatever was discovered last".
  Future<void> connect({String? deviceId});

  Future<void> requestInventory();

  Future<void> disconnect();

  Future<List<InventoryRound>> loadHistory();

  Future<void> dispose();

  /// Senarai barang yang dijangka ada dalam beg (EPC -> nama).
  /// Impl sebenar guna ini untuk menandakan hadir/hilang.
  Future<void> setExpected(List<Item> items) async {}

  /// Baca status CSV dari firmware (s,mode,mtu,age,reads,drops,...).
  Future<String> readStatus() async => '';

  /// Hidup/matikan mod data palsu pada firmware (ujian tanpa tag).
  Future<void> setMock({required bool on}) async {}

  /// Set semula pembilang dalam firmware.
  Future<void> resetCounters() async {}
}
