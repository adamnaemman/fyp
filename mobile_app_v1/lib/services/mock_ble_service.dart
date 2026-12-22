import 'dart:async';

import '../models/inventory_round.dart';
import '../models/item.dart';
import 'ble_service.dart';

/// Impl lalai — app mesti boleh dijalankan tanpa hardware (APP_SPEC.md).
///
/// Seed follows the v5 FigCraft design: six items in three pockets, four
/// present and `Wallet` + `Notebook` missing (Charger present in pocket C).
class MockBleService implements BleService {
  MockBleService({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  /// Device name shown on the Connect tab.
  static const String deviceName = 'BagSense-68CC';

  /// item name -> pocket. The last item is the one missing from the bag.
  static const Map<String, String> seedPockets = <String, String>{
    'Wallet': 'A',
    'Keys': 'A',
    'Phone': 'B',
    'Water bottle': 'B',
    'Notebook': 'C',
    'Charger': 'C',
  };

  static const List<String> _seedNames = <String>[
    'Wallet',
    'Keys',
    'Phone',
    'Water bottle',
    'Notebook',
    'Charger',
  ];

  /// Item yang sengaja tiada dalam beg (FigCraft v5 checklist: 4 of 6 present).
  static const Set<String> _missingNames = <String>{'Wallet', 'Notebook'};

  static const Duration _scanDelay = Duration(milliseconds: 900);
  static const Duration _connectDelay = Duration(milliseconds: 600);
  static const Duration _roundDelay = Duration(milliseconds: 1200);

  final DateTime Function() _clock;

  final StreamController<BleConnectionState> _stateController =
      StreamController<BleConnectionState>.broadcast();
  final StreamController<InventoryRound> _roundController =
      StreamController<InventoryRound>.broadcast();
  final StreamController<String> _deviceController =
      StreamController<String>.broadcast();

  BleConnectionState _state = BleConnectionState.disconnected;
  String _connectedName = deviceName;

  /// Device the simulator is currently connected to.
  String get connectedName => _connectedName;

  @override
  Stream<BleConnectionState> get connectionState => _stateController.stream;

  @override
  Stream<InventoryRound> get rounds => _roundController.stream;

  @override
  Stream<String> get discoveredDevices => _deviceController.stream;

  @override
  Future<void> scan() async {
    if (_state == BleConnectionState.scanning) {
      return;
    }
    _emitState(BleConnectionState.scanning);
    await Future<void>.delayed(_scanDelay);
    _deviceController.add(deviceName);
    _emitState(BleConnectionState.disconnected);
  }

  @override
  Future<void> connect({String? deviceId}) async {
    _connectedName = deviceId ?? deviceName;
    _emitState(BleConnectionState.connecting);
    await Future<void>.delayed(_connectDelay);
    _emitState(BleConnectionState.connected);
  }

  @override
  Future<void> requestInventory() async {
    // Delay ~1.2 s: cukup untuk menunjukkan keadaan "scanning" pada beg,
    // cukup pendek untuk demo dalam bilik.
    await Future<void>.delayed(_roundDelay);
    if (_state != BleConnectionState.connected) {
      return;
    }
    _roundController.add(
      InventoryRound(timestamp: _clock(), items: _buildItems()),
    );
  }

  @override
  Future<void> disconnect() async {
    _emitState(BleConnectionState.disconnected);
  }

  @override
  Future<List<InventoryRound>> loadHistory() async {
    // Satu round 2 jam lalu. Inilah asal teks "Last sync: 2 hours ago".
    return <InventoryRound>[
      InventoryRound(
        timestamp: _clock().subtract(const Duration(hours: 2)),
        items: _buildItems(),
      ),
    ];
  }

  @override
  Future<void> setExpected(List<Item> items) async {}

  @override
  Future<String> readStatus() async => 's,m,247,0,0,0,0,0,0';

  @override
  Future<void> setMock({required bool on}) async {}

  @override
  Future<void> resetCounters() async {}

  @override
  Future<void> dispose() async {
    await _stateController.close();
    await _roundController.close();
    await _deviceController.close();
  }

  void _emitState(BleConnectionState next) {
    _state = next;
    if (!_stateController.isClosed) {
      _stateController.add(next);
    }
  }

  List<Item> _buildItems() {
    final DateTime now = _clock();
    final DateTime readAt = DateTime(now.year, now.month, now.day, 8, 12);
    const Map<String, int?> rssi = <String, int?>{
      'Wallet': -41,
      'Keys': -58,
      'Phone': -62,
      'Water bottle': -66,
      'Notebook': null,
      'Charger': -72,
    };
    const Map<String, String> cats = <String, String>{
      'Wallet': 'Lain-lain',
      'Keys': 'Lain-lain',
      'Phone': 'Elektronik',
      'Water bottle': 'Makanan/Minuman',
      'Notebook': 'Buku',
      'Charger': 'Elektronik',
    };
    final List<Item> items = <Item>[];
    for (int i = 0; i < _seedNames.length; i++) {
      final String name = _seedNames[i];
      items.add(
        Item(
          id: 'item-${i + 1}',
          name: name,
          epc: 'E2806A96 0000 8027 FFFF ${(i + 4).toString().padLeft(4, '0')}',
          pocket: seedPockets[name] ?? 'A',
          present: !_missingNames.contains(name),
          category: cats[name] ?? 'Lain-lain',
          lastSeen: readAt,
          lastRssi: rssi[name],
        ),
      );
    }
    return items;
  }
}
