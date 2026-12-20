import 'dart:ui' show Size;

import 'package:bagsense_app/main.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// Widget tests for the v5 shell. The default [MockBleService] keeps the app
/// usable without hardware.
AppState _newState() => AppState(service: MockBleService());

void _setupPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _advance(WidgetTester tester, int ms) async {
  int left = ms;
  while (left > 0) {
    const int step = 50;
    await tester.pump(const Duration(milliseconds: step));
    left -= step;
  }
}

Future<void> _pumpToHome(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(BagSenseApp(state: state));
  await tester.pump(const Duration(milliseconds: 1600));
  await tester.pump();
  // Welcome screen: tap GET STARTED, then skip the tour.
  await tester.tap(find.text('MULA SEKARANG'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  if (find.text('Langkau').evaluate().isNotEmpty) {
    await tester.tap(find.text('Langkau'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  testWidgets('Splash -> welcome -> shell dengan navbar 4 tab', (WidgetTester tester) async {
    final AppState state = _newState();
    addTearDown(state.dispose);
    _setupPhone(tester);

    await tester.pumpWidget(BagSenseApp(state: state));
    expect(find.text('MULA SEKARANG'), findsNothing); // still on splash
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();
    expect(find.text('MULA SEKARANG'), findsOneWidget);

    await tester.tap(find.text('MULA SEKARANG'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // Tour bubble step 1 appears over the shell.
    expect(find.text('1/4'), findsOneWidget);
    await tester.tap(find.text('Langkau'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);
    expect(find.text('Beg'), findsOneWidget);
    expect(find.text('Senarai'), findsOneWidget);
    expect(find.text('Cari'), findsOneWidget);
    expect(find.text('Tetapan'), findsOneWidget);
  });

  testWidgets('Tukar bahasa BM -> EN di Tetapan', (WidgetTester tester) async {
    final AppState state = _newState();
    addTearDown(state.dispose);
    _setupPhone(tester);
    await _pumpToHome(tester, state);

    state.setLanguage('EN');
    await tester.pump();
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Lists'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('BM'), findsOneWidget);
    expect(find.text('EN'), findsOneWidget);
  });

  testWidgets('Scan -> connect -> scan -> checklist 5 of 6 (Charger hilang)', (WidgetTester tester) async {
    final AppState state = _newState();
    addTearDown(state.dispose);
    _setupPhone(tester);
    await _pumpToHome(tester, state);

    // first SCAN: search + connect
    await tester.tap(find.text('SCAN FOR BAGSENSE'));
    await tester.pump();
    expect(state.isSearching, isTrue);
    await _advance(tester, 1900);
    await tester.pumpAndSettle();
    expect(state.isConnected, isTrue);
    expect(find.text('Beg disambung'), findsOneWidget);

    // second SCAN: inventory round, opens the Checklist
    await tester.tap(find.text('SCAN FOR BAGSENSE'));
    await tester.pump();
    expect(state.inventoryBusy, isTrue);
    await _advance(tester, 1500);
    await tester.pumpAndSettle();

    expect(find.text('Senarai'), findsWidgets);
    expect(find.text('5 daripada 6 ada'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.text('Charger'), findsOneWidget);
    expect(find.text('tiada'), findsOneWidget);
  });

  test('AppState: addItem, addList dan toggleListItem berfungsi', () async {
    final AppState state = AppState(service: MockBleService());
    addTearDown(state.dispose);

    final item = state.addItem(name: 'Umbrella', category: 'Lain-lain', pocket: 'C', listId: 'daily');
    expect(item, isNotNull);
    expect(state.itemByName('Umbrella'), isNotNull);
    expect(state.listById('daily')!.items.contains('Umbrella'), isTrue);

    final list = state.addList('Balik kampung');
    expect(state.lists.any((l) => l.id == list.id), isTrue);

    state.toggleListItem(list.id, 'Wallet');
    expect(state.listById(list.id)!.items.contains('Wallet'), isTrue);
    state.toggleListItem(list.id, 'Wallet');
    expect(state.listById(list.id)!.items.contains('Wallet'), isFalse);
  });
}
