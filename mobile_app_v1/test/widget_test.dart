import 'package:bagsense_app/main.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/services/permission_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Widget tests for the v5 FigCraft-aligned flow. The default
/// [MockBleService] keeps the app usable without hardware.
AppState _newState() => AppState(
      service: MockBleService(),
      // Simulator mode: only Location is required at startup — pre-granted so
      // tests land on Home after onboarding.
      permissions: SimulatedPermissionService(initial: <AppPerm, PermStatus>{
        AppPerm.location: PermStatus.granted,
      }),
    );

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

/// Start order (English): splash (always, >= 1.5 s) -> onboarding slider
/// (first launch) -> permission gate (skipped when granted) -> shell.
Future<void> _pumpToHome(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(BagSenseApp(state: state));
  await tester.pump(const Duration(milliseconds: 1600));
  await tester.pumpAndSettle();
  // Onboarding slider: page 1 NEXT -> page 2 NEXT -> page 3 GET STARTED.
  await tester.tap(find.text('NEXT'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('NEXT'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('GET STARTED'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first run: splash -> onboarding slider -> shell (no permission screen in simulator)',
      (WidgetTester tester) async {
    final AppState state = _newState();
    addTearDown(state.dispose);
    _setupPhone(tester);
    expect(state.lang, 'EN');

    // Splash is always shown first.
    await tester.pumpWidget(BagSenseApp(state: state));
    expect(find.text('HOW TO USE · 3 STEPS'), findsNothing);
    expect(find.text('Permissions'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
    expect(find.text('HOW TO USE · 3 STEPS'), findsNothing); // still on splash (1.5 s minimum)
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    // Onboarding comes BEFORE any permissions screen.
    expect(find.text('HOW TO USE · 3 STEPS'), findsOneWidget);
    expect(find.text('Permissions'), findsNothing);
    expect(find.text('NEXT'), findsOneWidget);
    expect(find.text('GET STARTED'), findsNothing);
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    expect(find.text('AI & PRIVACY'), findsOneWidget);
    await tester.tap(find.text('NEXT'));
    await tester.pumpAndSettle();
    expect(find.text('PERMISSIONS'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);

    // GET STARTED requests the permissions; granted → permissions screen skipped.
    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();
    expect(state.onboarded, isTrue);
    expect(state.gpsGranted, isTrue);
    expect(find.text('ALLOW ALL'), findsNothing);

    // Shell — 4 tabs + Connect screen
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

    await tester.tap(find.byIcon(Icons.settings_rounded));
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

  testWidgets('Scan -> cari beg -> connected -> Scan now -> missing + checklist 4 of 6 (Beg tab)', (WidgetTester tester) async {
    final AppState state = _newState();
    addTearDown(state.dispose);
    _setupPhone(tester);
    await _pumpToHome(tester, state);

    // first SCAN: Searching for bag (1b) -> auto back when connected
    await tester.tap(find.text('SCAN FOR BAGSENSE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Searching for bag'), findsOneWidget);
    await _advance(tester, 2000);
    await tester.pumpAndSettle();
    expect(state.isConnected, isTrue);
    // Connected state: bag name, SCAN NOW, DISCONNECT, list switcher; no SCAN FOR BAGSENSE
    expect(find.text('Bag connected'), findsOneWidget);
    expect(find.text('BagSense-68CC'), findsWidgets);
    expect(find.text('SCAN NOW'), findsOneWidget);
    expect(find.text('DISCONNECT'), findsOneWidget);
    expect(find.text('ACTIVE LIST'), findsOneWidget);
    expect(find.text('SCAN FOR BAGSENSE'), findsNothing);

    // Scan now -> Loading (6) -> Missing item (3) with both missing items listed
    await tester.tap(find.text('SCAN NOW'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Scanning bag…'), findsOneWidget);
    await _advance(tester, 1600);
    await tester.pumpAndSettle();

    expect(state.missingItems.map((i) => i.name).toSet(), <String>{'Wallet', 'Notebook'});
    expect(find.text('WALLET'), findsOneWidget);
    expect(find.text('1 other items missing'), findsOneWidget);
    await tester.tap(find.text('Notebook'));
    await tester.pumpAndSettle();
    expect(find.text('NOTEBOOK'), findsOneWidget); // primary item switched

    // Back to the Beg tab: the checklist is embedded there
    await tester.tap(find.byIcon(Icons.backpack_rounded));
    await tester.pumpAndSettle();
    expect(find.text('4 of 6 present'), findsOneWidget);
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.text('Charger'), findsOneWidget);
    expect(find.text('missing'), findsWidgets);

    // List switcher: Class list (4 items) drives the checklist counts
    await tester.tap(find.text('Morning class'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 4 present'), findsOneWidget);
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    expect(find.text('4 of 6 present'), findsOneWidget);
  });

  testWidgets('Checklist -> Missing item -> GPS -> Peta lokasi', (WidgetTester tester) async {
    final AppState state = _newState();
    addTearDown(state.dispose);
    _setupPhone(tester);
    state.completeOnboarding();
    await tester.pumpWidget(BagSenseApp(state: state));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    // Cari tab -> hub -> find in bag (2h)
    await tester.tap(find.byIcon(Icons.location_on_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Pocket map'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    await tester.tap(find.text('Find in bag'));
    await tester.pumpAndSettle();
    expect(find.text('STRONGEST SIGNAL · KEYS'), findsOneWidget);
    expect(find.text('-58 dBm'), findsWidgets);
    expect(find.text('-41 dBm'), findsNothing); // missing Wallet shows no dBm

    // Checklist is reachable from the Lists tab via the Daily list card
    await tester.tap(find.byIcon(Icons.check_box_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Lists'), findsWidgets);
    expect(find.text('Daily'), findsOneWidget);
    await tester.tap(find.text('Daily'));
    await tester.pumpAndSettle();
    expect(find.textContaining('6 items · updated'), findsOneWidget);
  });

  testWidgets('Tour 4 langkah bermula dari Tetapan (Tentang)', (WidgetTester tester) async {
    final AppState state = _newState();
    addTearDown(state.dispose);
    _setupPhone(tester);
    state.completeOnboarding();
    await tester.pumpWidget(BagSenseApp(state: state));
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('ABOUT THE APP'), 400, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ABOUT THE APP'));
    await tester.pumpAndSettle();
    expect(find.text('1/4'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('1/4'), findsNothing);
    expect(state.tourSeen, isTrue);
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

  test('AppState: changePocket rekod sejarah + log; seed 4 of 6', () async {
    final AppState state = AppState(service: MockBleService());
    addTearDown(state.dispose);

    expect(state.presentCount, 4);
    expect(state.totalCount, 6);
    expect(state.missingItems.map((i) => i.name).toSet(), <String>{'Wallet', 'Notebook'});
    expect(state.lastSeenFor('Wallet'), isNotNull);

    final int before = state.pocketHistoryFor('Charger').length;
    state.changePocket('Charger', 'B');
    expect(state.itemByName('Charger')!.pocket, 'B');
    expect(state.pocketHistoryFor('Charger').length, before + 1);
    expect(state.pocketHistoryFor('Charger').first.pocket, 'B');
    expect(state.log.first.type, LogType.pocket);
  });

  Future<void> scanToChecklist(WidgetTester tester, AppState state) async {
    await _pumpToHome(tester, state);
    await tester.tap(find.text('SCAN FOR BAGSENSE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await _advance(tester, 2000);
    await tester.pumpAndSettle();
    await tester.tap(find.text('SCAN NOW'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await _advance(tester, 1600);
    await tester.pumpAndSettle();
    // Result goes to the Missing item screen; the checklist lives on the Beg tab.
    await tester.tap(find.byIcon(Icons.backpack_rounded));
    await tester.pumpAndSettle();
  }

  testWidgets('Aliran tag: Checklist -> Tag details -> Change location -> Saved -> Last location', (WidgetTester tester) async {
    final AppState state = _newState();
    addTearDown(state.dispose);
    _setupPhone(tester);
    await scanToChecklist(tester, state);

    await tester.tap(find.text('Keys'));
    await tester.pumpAndSettle();
    expect(find.text('Tag details'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CHANGE LOCATION'));
    await tester.pumpAndSettle();
    expect(find.text('Change location'), findsOneWidget);

    await tester.tap(find.text('Pocket B · Front'));
    await tester.pump();
    await tester.tap(find.text('SAVE LOCATION'));
    await tester.pumpAndSettle();
    expect(find.text('Location saved'), findsOneWidget);
    expect(state.itemByName('Keys')!.pocket, 'B');

    await tester.tap(find.text('DONE'));
    await tester.pumpAndSettle();
    expect(find.text('Last location'), findsOneWidget);
    expect(state.itemByName('Keys')!.pocket, 'B');
  });

  testWidgets('Aliran tambah barang (manual): + ADD ITEM -> Add item -> Fill in manually -> Item form -> Item saved -> Done',
      (WidgetTester tester) async {
    final AppState state = _newState();
    addTearDown(state.dispose);
    _setupPhone(tester);
    await scanToChecklist(tester, state);

    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ ADD ITEM'));
    await tester.pumpAndSettle();
    // ONE entry: camera / gallery / manual chooser
    expect(find.text('Add item'), findsOneWidget);
    expect(find.text('CAMERA'), findsOneWidget);
    expect(find.text('GALLERY'), findsOneWidget);
    expect(find.text('FILL IN MANUALLY'), findsOneWidget);

    await tester.tap(find.text('FILL IN MANUALLY'));
    await tester.pumpAndSettle();
    expect(find.text('Item form'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Power bank');
    await tester.drag(find.byType(ListView).last, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SAVE ITEM'));
    await tester.pumpAndSettle();
    expect(find.text('Item saved'), findsOneWidget);
    expect(state.itemByName('Power bank'), isNotNull);

    await tester.tap(find.text('DONE'));
    await tester.pumpAndSettle();
    expect(find.text('Daily bag'), findsOneWidget);
    expect(find.text('Power bank'), findsOneWidget);
  });
}
