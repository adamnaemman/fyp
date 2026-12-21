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
  // Welcome screen (English): tap GET STARTED, then skip the tour.
  await tester.tap(find.text('GET STARTED'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  if (find.text('Skip').evaluate().isNotEmpty) {
    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  testWidgets('app mula dalam English: splash -> welcome -> shell 4 tab', (WidgetTester tester) async {
    final AppState state = _newState();
    addTearDown(state.dispose);
    _setupPhone(tester);
    expect(state.lang, 'EN');

    await tester.pumpWidget(BagSenseApp(state: state));
    expect(find.text('GET STARTED'), findsNothing); // still on splash
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();
    expect(find.text('GET STARTED'), findsOneWidget);

    await tester.tap(find.text('GET STARTED'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // Tour bubble step 1 appears over the shell.
    expect(find.text('1/4'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('SCAN FOR BAGSENSE'), findsOneWidget);
    expect(find.text('Bag'), findsOneWidget);
    expect(find.text('Lists'), findsOneWidget);
    expect(find.text('Find'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('Tukar bahasa EN -> BM di Settings', (WidgetTester tester) async {
    final AppState state = _newState();
    addTearDown(state.dispose);
    _setupPhone(tester);
    await _pumpToHome(tester, state);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    await tester.tap(find.text('BM'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Tetapan'), findsWidgets);
    expect(find.text('Bahasa'), findsOneWidget);
    state.setLanguage('EN');
    await tester.pump();
    expect(find.text('Settings'), findsWidgets);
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
    expect(find.text('Bag connected'), findsOneWidget);

    // second SCAN: inventory round, opens the Checklist
    await tester.tap(find.text('SCAN FOR BAGSENSE'));
    await tester.pump();
    expect(state.inventoryBusy, isTrue);
    await _advance(tester, 1500);
    await tester.pumpAndSettle();

    expect(find.text('Checklist'), findsOneWidget);
    expect(find.text('5 of 6 present'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.text('Charger'), findsOneWidget);
    expect(find.text('missing'), findsWidgets);
  });

  test('AppState: addItem, removeItem, addList dan toggleListItem berfungsi', () async {
    final AppState state = AppState(service: MockBleService());
    addTearDown(state.dispose);

    final item = state.addItem(name: 'Umbrella', category: 'Lain-lain', pocket: 'C', listId: 'daily');
    expect(item, isNotNull);
    expect(state.itemByName('Umbrella'), isNotNull);
    expect(state.listById('daily')!.items.contains('Umbrella'), isTrue);

    // removeItem drops it from the catalogue and from every list.
    expect(state.removeItem('Umbrella'), isTrue);
    expect(state.itemByName('Umbrella'), isNull);
    expect(state.listById('daily')!.items.contains('Umbrella'), isFalse);
    expect(state.log.first.type, LogType.removed);
    expect(state.removeItem('Umbrella'), isFalse);

    final list = state.addList('Balik kampung');
    expect(state.lists.any((l) => l.id == list.id), isTrue);

    state.toggleListItem(list.id, 'Wallet');
    expect(state.listById(list.id)!.items.contains('Wallet'), isTrue);
    state.toggleListItem(list.id, 'Wallet');
    expect(state.listById(list.id)!.items.contains('Wallet'), isFalse);
  });
}
