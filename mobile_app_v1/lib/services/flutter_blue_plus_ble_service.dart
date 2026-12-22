import 'dart:async';
import 'dart:convert';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/inventory_round.dart';
import '../models/item.dart';
import 'ble_service.dart';

/// Impl BLE sebenar — ikut kontrak firmware bagsense_ble (design v2).
///
/// Servis 6b1d0001..., notify EPC 6b1d0002..., write kawalan 6b1d0003...,
/// status read 6b1d0004....
///
/// Tiga bentuk muatan: JSON penuh (MTU >= 82), JSON pendek (42..81),
/// binari 13 bait (< 42) — [seq][12 bait EPC].
class FlutterBluePlusBleService implements BleService {
  static final Guid kServiceUuid = Guid('6b1d0001-9a3f-4f6e-b0a1-1c2d3e4f5a61');
  static final Guid kEpcUuid = Guid('6b1d0002-9a3f-4f6e-b0a1-1c2d3e4f5a61');
  static final Guid kCtrlUuid = Guid('6b1d0003-9a3f-4f6e-b0a1-1c2d3e4f5a61');
  static final Guid kStatusUuid = Guid('6b1d0004-9a3f-4f6e-b0a1-1c2d3e4f5a61');

  static const String kNamePrefix = 'BagSense';

  final StreamController<BleConnectionState> _stateController =
      StreamController<BleConnectionState>.broadcast();
  final StreamController<InventoryRound> _roundController =
      StreamController<InventoryRound>.broadcast();
  final StreamController<String> _deviceController =
      StreamController<String>.broadcast();

  BluetoothDevice? _device;
  BluetoothCharacteristic? _epcChar;
  BluetoothCharacteristic? _ctrlChar;
  BluetoothCharacteristic? _statusChar;

  StreamSubscription<List<int>>? _epcSub;
  StreamSubscription<BluetoothConnectionState>? _connSub;
  StreamSubscription<List<ScanResult>>? _scanSub;

  final Map<String, Item> _expected = <String, Item>{};
  final Map<String, DateTime> _seen = <String, DateTime>{};
  final Map<String, int> _rssi = <String, int>{};
  final List<String> _devices = <String>[];
  final Map<String, BluetoothDevice> _found = <String, BluetoothDevice>{};

  DateTime? _lastEmit;
  bool _emitting = false;

  @override
  Stream<BleConnectionState> get connectionState => _stateController.stream;

  @override
  Stream<InventoryRound> get rounds => _roundController.stream;

  @override
  Stream<String> get discoveredDevices => _deviceController.stream;

  @override
  Future<void> setExpected(List<Item> items) async {
    _expected
      ..clear()
      ..addEntries(items.map(
          (Item i) => MapEntry<String, Item>(i.epc.toUpperCase(), i)));
  }

  @override
  Future<String> readStatus() async {
    final BluetoothCharacteristic? c = _statusChar;
    if (c == null) {
      return '';
    }
    final List<int> raw = await c.read();
    return utf8.decode(raw, allowMalformed: true);
  }

  @override
  Future<void> scan() async {
    try {
      await FlutterBluePlus.adapterState
          .where((BluetoothAdapterState s) => s == BluetoothAdapterState.on)
          .first
          .timeout(const Duration(seconds: 5));
    } catch (_) {
      // adapter belum sedia; cuba juga
    }

    _devices.clear();
    _found.clear();
    _stateController.add(BleConnectionState.scanning);

    _scanSub ??= FlutterBluePlus.onScanResults.listen((List<ScanResult> results) {
      for (final ScanResult r in results) {
        final String name = r.advertisementData.advName.isNotEmpty
            ? r.advertisementData.advName
            : r.device.platformName;
        if (name.startsWith(kNamePrefix)) {
          _found[name] = r.device; // keep every discovered bag by name
          if (!_devices.contains(name)) {
            _devices.add(name);
            _device = r.device;
            _deviceController.add(name);
          }
        }
      }
    });

    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 8));
    await Future<void>.delayed(const Duration(seconds: 8));
    await FlutterBluePlus.stopScan();
    _stateController.add(BleConnectionState.disconnected);
  }

  @override
  Future<void> connect({String? deviceId}) async {
    if (_device?.isConnected == true && (deviceId == null || _found[deviceId] == _device)) {
      return;
    }
    final BluetoothDevice? target = deviceId == null ? _device : _found[deviceId];
    if (target == null) {
      throw StateError(deviceId == null
          ? 'Tiada peranti BagSense ditemui. Tekan SCAN dahulu.'
          : 'Peranti $deviceId tidak dijumpai. Tekan SCAN dahulu.');
    }
    _device = target;
    _stateController.add(BleConnectionState.connecting);
    try {
      // License.nonprofit: projek FYP, kerja pendidikan bukan komersial.
      await target.connect(
        license: License.nonprofit,
        mtu: 247,
        timeout: const Duration(seconds: 15),
      );
    } catch (e) {
      _stateController.add(BleConnectionState.disconnected);
      rethrow;
    }

    _connSub?.cancel();
    _connSub = target.connectionState.listen((BluetoothConnectionState s) {
      if (s == BluetoothConnectionState.disconnected) {
        _stateController.add(BleConnectionState.disconnected);
      }
    });

    final List<BluetoothService> services = await target.discoverServices();
    for (final BluetoothService s in services) {
      for (final BluetoothCharacteristic c in s.characteristics) {
        if (c.uuid == kEpcUuid) {
          _epcChar = c;
        } else if (c.uuid == kCtrlUuid) {
          _ctrlChar = c;
        } else if (c.uuid == kStatusUuid) {
          _statusChar = c;
        }
      }
    }
    if (_epcChar == null || _ctrlChar == null) {
      throw StateError('Ciri BagSense tidak dijumpai pada peranti ini.');
    }

    await _epcChar!.setNotifyValue(true);
    _epcSub?.cancel();
    _epcSub = _epcChar!.onValueReceived.listen(_onPayload);

    _stateController.add(BleConnectionState.connected);
    await _send('{"cmd":"scan","on":true}');
  }

  DateTime? _lastScanCmd;

  @override
  Future<void> requestInventory() async {
    _seen.clear();
    _rssi.clear();
    final DateTime now = DateTime.now();
    // Elak arahan bertindih bila butang ditekan berulang.
    if (_lastScanCmd == null ||
        now.difference(_lastScanCmd!).inMilliseconds > 800) {
      _lastScanCmd = now;
      await _send('{"cmd":"scan","on":true}');
    }
    await _emitRound(force: true);
  }

  @override
  Future<void> setMock({required bool on}) => _send('{"cmd":"mock","on":$on}');

  @override
  Future<void> resetCounters() => _send('{"cmd":"reset"}');

  @override
  Future<void> disconnect() async {
    await _epcSub?.cancel();
    await _connSub?.cancel();
    _epcSub = null;
    _connSub = null;
    try {
      await _device?.disconnect();
    } catch (_) {
      // sudah terputus
    }
    _device = null;
    _epcChar = null;
    _ctrlChar = null;
    _statusChar = null;
    _stateController.add(BleConnectionState.disconnected);
  }

  @override
  Future<List<InventoryRound>> loadHistory() async => <InventoryRound>[];

  @override
  Future<void> dispose() async {
    await _scanSub?.cancel();
    await disconnect();
    await _stateController.close();
    await _roundController.close();
    await _deviceController.close();
    await FlutterBluePlus.stopScan();
  }

  Future<void> _send(String json) async {
    final BluetoothCharacteristic? c = _ctrlChar;
    if (c == null) {
      return;
    }
    await c.write(utf8.encode(json), withoutResponse: false);
  }

  void _onPayload(List<int> data) {
    String? epc;
    int? rssi;
    if (data.length == 13) {
      epc = _hex(data.sublist(1));
    } else {
      try {
        final Object? decoded =
            jsonDecode(utf8.decode(data, allowMalformed: true));
        if (decoded is Map<String, dynamic>) {
          epc = (decoded['epc'] ?? decoded['e']) as String?;
          rssi = (decoded['rssi'] as num?)?.toInt();
        }
      } catch (_) {
        return;
      }
    }
    if (epc == null || epc.length != 24) {
      return;
    }
    final String key = epc.toUpperCase();
    _seen[key] = DateTime.now();
    if (rssi != null) {
      _rssi[key] = rssi;
    }
    unawaited(_emitRound());
  }

  Future<void> _emitRound({bool force = false}) async {
    final DateTime now = DateTime.now();
    if (!force &&
        _lastEmit != null &&
        now.difference(_lastEmit!).inMilliseconds < 300) {
      return;
    }
    if (_emitting) {
      return;
    }
    _emitting = true;
    _lastEmit = now;

    final List<Item> items = <Item>[];
    final Set<String> handled = <String>{};

    for (final Item expected in _expected.values) {
      handled.add(expected.epc.toUpperCase());
      final DateTime? seenAt = _seen[expected.epc.toUpperCase()];
      items.add(expected.copyWith(
        present: seenAt != null,
        lastSeen: seenAt ?? expected.lastSeen,
        lastRssi: _rssi[expected.epc.toUpperCase()] ?? expected.lastRssi,
      ));
    }
    for (final String epc in _seen.keys) {
      if (handled.contains(epc)) {
        continue;
      }
      items.add(Item(
        id: 'tag-$epc',
        name: 'Tag ${epc.substring(epc.length - 6)}',
        epc: epc,
        pocket: '?',
        present: true,
        lastSeen: _seen[epc],
        lastRssi: _rssi[epc],
      ));
    }

    if (items.isNotEmpty) {
      _roundController.add(InventoryRound(timestamp: now, items: items));
    }
    _emitting = false;
  }

  static String _hex(List<int> bytes) => bytes
      .map((int b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
      .join();
}
