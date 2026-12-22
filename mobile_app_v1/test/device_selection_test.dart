import 'package:bagsense_app/screens/beg_tab.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:bagsense_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

AppState _state({FakeBleService? fake}) => AppState(
      service: fake ?? MockBleService(),
      permissions: FakePermissionService(),
      location: FakeLocationService(),
    );

Future<void> _advance(WidgetTester tester, int ms) async {
  int left = ms;
  while (left > 0) {
    await tester.pump(const Duration(milliseconds: 50));
    left -= 50;
  }
}

Future<void> _pumpBeg(WidgetTester tester, AppState s) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  s.completeOnboarding();
  await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: BgScaffold(child: BegTab(state: s))));
  await tester.pumpAndSettle();
}

void main() {
  group('connectBag(deviceId:)', () {
    test('tapping BagSense-9A99 connects 9A99 — the scanned 68CC never overwrites it', () async {
      final FakeBleService ble = FakeBleService(); // scan() emits BagSense-68CC
      final AppState s = _state(fake: ble);
      addTearDown(s.dispose);

      await s.connectBag(deviceId: 'BagSense-9A99');
      expect(ble.lastConnectDevice, 'BagSense-9A99');
      expect(s.selectedDevice, 'BagSense-9A99');
      expect(s.connectedDeviceName, 'BagSense-9A99');
    });

    test('scan-any (no device selected) connects the device the scan found', () async {
      final FakeBleService ble = FakeBleService();
      final AppState s = _state(fake: ble);
      addTearDown(s.dispose);

      await s.connectBag();
      expect(ble.lastConnectDevice, 'BagSense-68CC');
      expect(s.selectedDevice, 'BagSense-68CC');
      expect(s.connectedDeviceName, 'BagSense-68CC');
    });
  });

  group('Beg tab known-bags list', () {
    testWidgets('tap BagSense-9A99 → Searching shows 9A99, connected card shows 9A99', (WidgetTester tester) async {
      final AppState s = _state();
      addTearDown(s.dispose);
      await _pumpBeg(tester, s);

      // Both remembered bags are listed, not connected yet.
      expect(find.text('BagSense-68CC'), findsOneWidget);
      expect(find.text('BagSense-9A99'), findsOneWidget);
      expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);

      await tester.tap(find.text('BagSense-9A99'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Searching screen title with the tapped device (not the first/68CC).
      expect(find.text('Searching for BagSense-9A99…'), findsOneWidget);
      expect(find.text('Searching for BagSense-68CC…'), findsNothing);
      expect(s.selectedDevice, 'BagSense-9A99');

      // Simulator: scan 900 ms + connect 600 ms, then the screen pops back.
      await _advance(tester, 1700);
      await tester.pumpAndSettle();
      expect(s.isConnected, isTrue);
      expect(s.selectedDevice, 'BagSense-9A99');
      expect(find.text('BagSense-9A99'), findsOneWidget);
      expect(find.text('BagSense-68CC'), findsNothing);
      expect(find.text('Bag connected'), findsOneWidget);
    });

    testWidgets('SCAN FOR BAGSENSE with nothing selected scans any bag and shows what it found',
        (WidgetTester tester) async {
      final AppState s = _state();
      addTearDown(s.dispose);
      await _pumpBeg(tester, s);

      await tester.tap(find.text('SCAN FOR BAGSENSE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Nothing selected yet: generic title, not a hard-coded device.
      expect(find.text('Searching for a BagSense bag…'), findsOneWidget);
      expect(find.text('Searching for BagSense-68CC…'), findsNothing);

      // After the scan delay (900 ms) the simulator reports BagSense-68CC → shown as found.
      await _advance(tester, 900);
      expect(find.text('Searching for BagSense-68CC…'), findsOneWidget);

      await _advance(tester, 800);
      await tester.pumpAndSettle();
      expect(s.isConnected, isTrue);
      expect(s.selectedDevice, 'BagSense-68CC');
      expect(find.text('BagSense-68CC'), findsOneWidget);
    });
  });
}
