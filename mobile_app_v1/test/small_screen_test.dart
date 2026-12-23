import 'dart:typed_data';

import 'package:bagsense_app/screens/add_item_chooser.dart';
import 'package:bagsense_app/screens/ai_review_screen.dart';
import 'package:bagsense_app/screens/all_items_screen.dart';
import 'package:bagsense_app/screens/assistant_screen.dart';
import 'package:bagsense_app/screens/beg_tab.dart';
import 'package:bagsense_app/screens/bluetooth_off_screen.dart';
import 'package:bagsense_app/screens/bulk_review_screen.dart';
import 'package:bagsense_app/screens/change_location_screen.dart';
import 'package:bagsense_app/screens/checklist_screen.dart';
import 'package:bagsense_app/screens/checkpoints_screen.dart';
import 'package:bagsense_app/screens/diagnostics_screen.dart';
import 'package:bagsense_app/screens/find_hub_screen.dart';
import 'package:bagsense_app/screens/find_item_detail_screen.dart';
import 'package:bagsense_app/screens/foreign_tag_screen.dart';
import 'package:bagsense_app/screens/history_screen.dart';
import 'package:bagsense_app/screens/item_detail_screen.dart';
import 'package:bagsense_app/screens/item_form_screen.dart';
import 'package:bagsense_app/screens/item_saved_screen.dart';
import 'package:bagsense_app/screens/last_seen_screen.dart';
import 'package:bagsense_app/screens/list_detail_screen.dart';
import 'package:bagsense_app/screens/lists_tab.dart';
import 'package:bagsense_app/screens/location_saved_screen.dart';
import 'package:bagsense_app/screens/missing_screen.dart';
import 'package:bagsense_app/screens/permissions_screen.dart';
import 'package:bagsense_app/screens/pocket_map_screen.dart';
import 'package:bagsense_app/screens/register_tag_screen.dart';
import 'package:bagsense_app/screens/search_tab.dart';
import 'package:bagsense_app/screens/searching_screen.dart';
import 'package:bagsense_app/screens/settings_tab.dart';
import 'package:bagsense_app/screens/splash_screen.dart';
import 'package:bagsense_app/screens/system_permission_screen.dart';
import 'package:bagsense_app/screens/welcome_screen.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:bagsense_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

/// Phase 6: every screen must lay out without overflow at 360x800 with a
/// large text scale (1.3x).
void main() {
  final List<String> failures = <String>[];

  Future<void> check(WidgetTester tester, String name, Widget screen, {bool wrapScaffold = false}) async {
    tester.view.physicalSize = const Size(360 * 2, 800 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final AppState s = AppState(
      service: MockBleService(),
      permissions: FakePermissionService(),
      location: FakeLocationService(),
    );
    s.completeOnboarding();
    await s.refreshPermissions();
    final Widget body = wrapScaffold ? BgScaffold(child: screen) : screen;
    final List<String> errs = <String>[];
    final void Function(FlutterErrorDetails)? prev = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails d) {
      errs.add(d.toString());
    };
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: MediaQuery(
        data: const MediaQueryData(size: Size(360, 800), textScaler: TextScaler.linear(1.3)),
        child: body,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    FlutterError.onError = prev;
    final Object? pending = tester.takeException();
    if (pending != null) errs.add('$pending');
    for (final String e in errs) {
      if (e.contains('overflowed')) failures.add('$name @1.3x: $e');
    }
    s.dispose();
  }

  testWidgets('all screens fit 360x800 with 1.3x text', (WidgetTester tester) async {
    final AppState s = AppState(service: MockBleService(), permissions: FakePermissionService());
    addTearDown(s.dispose);
    final Uint8List img = Uint8List.fromList(<int>[1, 2, 3]);

    // Onboarding
    await check(tester, 'splash', SplashScreen(onDone: () {}));
    await tester.pump(const Duration(seconds: 2));
    s.completeOnboarding();
    await check(tester, '0a permissions', PermissionsScreen(state: s, onNext: () {}));
    await check(tester, '0b welcome', WelcomeScreen(state: s, onStart: () {}, onSkip: () {}));
    await check(tester, '0c system', SystemPermissionScreen(state: s, onDone: () {}));

    // Tabs + hub
    await check(tester, 'beg tab', BegTab(state: s), wrapScaffold: true);
    await check(tester, 'lists tab', ListsTab(state: s), wrapScaffold: true);
    await check(tester, 'cari hub', FindHubScreen(state: s), wrapScaffold: true);
    await check(tester, 'settings tab', SettingsTab(state: s), wrapScaffold: true);

    // Screens
    await check(tester, '0d bt off', BluetoothOffScreen(state: s));
    await check(tester, '1b searching', SearchingScreen(state: s));
    await check(tester, '2 checklist', ChecklistScreen(state: s));
    await check(tester, '2a pocket map', PocketMapScreen(state: s));
    await check(tester, '2b item detail', ItemDetailScreen(state: s, itemName: 'Charger'));
    await check(tester, '2c change location', ChangeLocationScreen(state: s, itemName: 'Charger'));
    await check(tester, '2d location saved', LocationSavedScreen(state: s, itemName: 'Charger', oldPocket: 'B', newPocket: 'C'));
    await check(tester, '2e history', HistoryScreen(state: s));
    await check(tester, '2f last seen', LastSeenScreen(state: s, itemName: 'Wallet'));
    await check(tester, '2g item detail (missing)', FindItemDetailScreen(state: s, itemName: 'Wallet'));
    await check(tester, '2g item detail (present)', FindItemDetailScreen(state: s, itemName: 'Keys'));
    await check(tester, '2h find', BgScaffold(child: SearchTab(state: s)));
    await check(tester, '3 missing', MissingScreen(state: s));
    await check(tester, '5a list detail', ListDetailScreen(state: s, listId: 'class'));
    await check(tester, '5b register tag', RegisterTagScreen(state: s));
    await check(tester, '5d foreign tag', ForeignTagScreen(state: s));
    await check(tester, '5e ai review', AiReviewScreen(state: s));
    await check(tester, '5e ai review (photo)', AiReviewScreen(state: s, initialImage: img));
    await check(tester, '5f item form', ItemFormScreen(state: s));
    await check(tester, '5f item form edit', ItemFormScreen(state: s, editItem: s.itemByName('Charger')));
    await check(tester, '5g bulk review', BulkReviewScreen(state: s));
    await check(tester, '5h item saved', ItemSavedScreen(state: s, itemName: 'Charger'));
    await check(tester, 'all items', AllItemsScreen(state: s));
    await check(tester, 'add item chooser', AddItemChooser(state: s));
    await check(tester, 'checkpoints', CheckpointsScreen(state: s));
    await check(tester, 'diagnostics', DiagnosticsScreen(state: s));
    await check(tester, 'assistant', AssistantScreen(state: s));

    expect(failures, isEmpty, reason: failures.join(' | '));
  });
}
