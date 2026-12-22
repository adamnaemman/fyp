import 'dart:typed_data';

import 'package:bagsense_app/screens/add_item_chooser.dart';
import 'package:bagsense_app/screens/ai_review_screen.dart';
import 'package:bagsense_app/screens/all_items_screen.dart';
import 'package:bagsense_app/screens/item_detail_screen.dart';
import 'package:bagsense_app/screens/item_form_screen.dart';
import 'package:bagsense_app/services/ai_autofill_service.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/services/permission_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:bagsense_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'fakes.dart';

class _FakeAiService extends AiAutofillService {
  _FakeAiService({this.result, this.error});

  final AiSuggestion? result;
  final String? error;

  @override
  Future<AiSuggestion> suggestFromImage(Uint8List imageBytes, {String mime = 'image/jpeg'}) async {
    if (error != null) throw AiAutofillException(error!);
    return result!;
  }
}

/// Minimal bytes that Image.memory can decode? Not needed — the photo card
/// only shows Image.memory when the widget is laid out; tests do not decode
/// pixels (Flutter test uses a fake image codec that completes with an error
/// widget). A tiny 1x1 PNG keeps it safe.
final Uint8List _kPng = Uint8List.fromList(<int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x62, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

AppState _state({FakePermissionService? perms}) => AppState(
      service: MockBleService(),
      permissions: perms ?? FakePermissionService(statuses: <AppPerm, PermStatus>{AppPerm.camera: PermStatus.granted}),
      location: FakeLocationService(),
    );

Future<void> _pump(WidgetTester tester, AppState s, Widget home) async {
  await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: home));
  await tester.pumpAndSettle();
}

AiSuggestion _suggestion({double? confidence}) => AiSuggestion(
      name: 'Power bank',
      candidates: <String>['Power bank', 'Charger', 'Adaptor'],
      category: 'Elektronik',
      confidence: confidence,
    );

void main() {
  group('5e AI Review → 5f pocket & tag → 5h saved', () {
    testWidgets('photo + AI: 3 names and a category → ACCEPT & SAVE → pocket & tag → SAVE ITEM → Item saved',
        (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state();
      addTearDown(s.dispose);
      await _pump(
        tester,
        s,
        AiReviewScreen(
          state: s,
          initialImage: _kPng,
          aiService: _FakeAiService(
            result: const AiSuggestion(
              name: 'Power bank',
              candidates: <String>['Power bank', 'Charger', 'Adaptor'],
              category: 'Elektronik',
            ),
          ),
        ),
      );

      expect(find.text('AI Review'), findsOneWidget);
      expect(find.text('Power bank'), findsOneWidget);
      expect(find.text('Charger'), findsOneWidget);
      expect(find.text('Adaptor'), findsOneWidget);
      // category chosen by AI (one of the 6) is selected; all 6 are offered (EN labels)
      expect(find.text('Documents'), findsOneWidget);
      expect(find.text('Books'), findsOneWidget);

      // change category to Dokument (Documents), then accept
      await tester.tap(find.text('Documents'));
      await tester.pump();
      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ACCEPT & SAVE'));
      await tester.pumpAndSettle();

      // 5f · pocket & tag step
      expect(find.text('Item form'), findsOneWidget);
      await tester.drag(find.byType(ListView).last, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pocket B · Front'));
      await tester.pump();
      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SAVE ITEM'));
      await tester.pumpAndSettle();

      expect(find.text('Item saved'), findsOneWidget);
      expect(s.itemByName('Power bank'), isNotNull);
      expect(s.itemByName('Power bank')!.pocket, 'B');
      expect(s.itemByName('Power bank')!.category, 'Dokumen');
      expect(s.listById('daily')!.items, contains('Power bank'));
    });

    testWidgets('low confidence shows a warning but still allows saving', (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state();
      addTearDown(s.dispose);
      await _pump(
        tester,
        s,
        AiReviewScreen(state: s, initialImage: _kPng, aiService: _FakeAiService(result: _suggestion(confidence: 0.2))),
      );
      expect(find.text('AI is not very sure — check the name before saving.'), findsOneWidget);
      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.text('ACCEPT & SAVE'), findsOneWidget);
    });

    testWidgets('offline: message shown, EDIT NAME / CATEGORY (manual form) still works', (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state();
      addTearDown(s.dispose);
      await _pump(
        tester,
        s,
        AiReviewScreen(state: s, initialImage: _kPng, aiService: _FakeAiService(error: 'network')),
      );
      expect(find.text('No internet connection. Fill it in manually or try again.'), findsOneWidget);
      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EDIT NAME / CATEGORY'));
      await tester.pumpAndSettle();
      expect(find.text('Item form'), findsOneWidget);
    });

    testWidgets('timeout: message shown', (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state();
      addTearDown(s.dispose);
      await _pump(
        tester,
        s,
        AiReviewScreen(state: s, initialImage: _kPng, aiService: _FakeAiService(error: 'timeout')),
      );
      expect(find.text('AI timed out. Check your connection and try again.'), findsOneWidget);
    });

    testWidgets('bad JSON: message shown', (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state();
      addTearDown(s.dispose);
      await _pump(
        tester,
        s,
        AiReviewScreen(state: s, initialImage: _kPng, aiService: _FakeAiService(error: 'bad_json')),
      );
      expect(find.text('The AI response was invalid. Try again or fill it in manually.'), findsOneWidget);
    });
  });

  group('Add-item chooser (single entry)', () {
    testWidgets('gallery → photo picked → AI Review with the AI result', (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state();
      addTearDown(s.dispose);
      await _pump(
        tester,
        s,
        AddItemChooser(
          state: s,
          pickImage: (BuildContext ctx, ImageSource src) async => src == ImageSource.gallery ? _kPng : null,
          aiService: _FakeAiService(result: _suggestion()),
        ),
      );
      expect(find.text('Add item'), findsOneWidget);
      await tester.tap(find.text('GALLERY'));
      await tester.pumpAndSettle();
      expect(find.text('AI Review'), findsOneWidget);
      expect(find.text('Power bank'), findsOneWidget);
    });

    testWidgets('camera denied: explanation dialog with TRY AGAIN / OPEN SETTINGS; manual still works',
        (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.camera: PermStatus.permanentlyDenied,
      });
      final AppState s = AppState(service: MockBleService(), permissions: perms, location: FakeLocationService());
      addTearDown(s.dispose);
      await s.refreshPermissions();
      int picked = 0;
      await _pump(
        tester,
        s,
        AddItemChooser(
          state: s,
          pickImage: (BuildContext ctx, ImageSource src) async {
            picked++;
            return _kPng;
          },
        ),
      );
      await tester.tap(find.text('CAMERA'));
      await tester.pumpAndSettle();
      expect(find.text('Camera permission needed'), findsOneWidget);
      expect(find.text('OPEN SETTINGS'), findsOneWidget);
      expect(picked, 0); // picker never opened without permission
      await tester.tap(find.text('CLOSE'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('FILL IN MANUALLY'));
      await tester.pumpAndSettle();
      expect(find.text('Item form'), findsOneWidget);
    });

    testWidgets('camera allowed: TRY AGAIN requests permission then opens the AI review', (WidgetTester tester) async {
      _phone(tester);
      final FakePermissionService perms = FakePermissionService(statuses: <AppPerm, PermStatus>{
        AppPerm.camera: PermStatus.denied,
      });
      perms.queue[AppPerm.camera] = <PermStatus>[PermStatus.granted];
      final AppState s = AppState(service: MockBleService(), permissions: perms, location: FakeLocationService());
      addTearDown(s.dispose);
      await s.refreshPermissions();
      await _pump(
        tester,
        s,
        AddItemChooser(
          state: s,
          pickImage: (BuildContext ctx, ImageSource src) async => _kPng,
          aiService: _FakeAiService(result: _suggestion()),
        ),
      );
      await tester.tap(find.text('CAMERA'));
      await tester.pumpAndSettle();
      expect(find.text('Camera permission needed'), findsOneWidget);
      await tester.tap(find.text('TRY AGAIN'));
      await tester.pumpAndSettle();
      expect(find.text('AI Review'), findsOneWidget);
    });
  });

  group('Item form — duplicate tag', () {
    testWidgets('existing EPC is rejected with the owner name; GENERATE then saves', (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state();
      addTearDown(s.dispose);
      final String walletEpc = s.itemByName('Wallet')!.epc;
      await _pump(tester, s, ItemFormScreen(state: s));

      await tester.enterText(find.byType(TextField).first, 'New thing');
      await tester.enterText(find.byType(TextField).at(2), walletEpc);
      await tester.drag(find.byType(ListView).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SAVE ITEM'));
      await tester.pumpAndSettle();
      expect(find.text('This EPC is already used by Wallet'), findsOneWidget);
      expect(s.itemByName('New thing'), isNull);

      await tester.drag(find.byType(ListView).last, const Offset(0, 300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('GENERATE'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SAVE ITEM'));
      await tester.pumpAndSettle();
      expect(find.text('Item saved'), findsOneWidget);
      expect(s.itemByName('New thing'), isNotNull);
    });
  });

  group('All items — search, edit, delete with confirmation', () {
    testWidgets('search filters; edit renames the item; delete asks for confirmation', (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state();
      addTearDown(s.dispose);
      await _pump(tester, s, AllItemsScreen(state: s));

      expect(find.text('All items'), findsOneWidget);
      expect(find.text('6 items in the catalogue'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'note');
      await tester.pumpAndSettle();
      expect(find.text('Notebook'), findsOneWidget);
      expect(find.text('Wallet'), findsNothing);
      await tester.tap(find.text('Notebook'));
      await tester.pumpAndSettle();
      expect(find.text('Tag details'), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wallet'));
      await tester.pumpAndSettle();
      expect(find.text('Tag details'), findsOneWidget);

      // Edit
      await tester.drag(find.byType(ListView).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EDIT ITEM'));
      await tester.pumpAndSettle();
      expect(find.text('Edit item'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Dompet');
      await tester.drag(find.byType(ListView).last, const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SAVE ITEM'));
      await tester.pumpAndSettle();
      expect(s.itemByName('Dompet'), isNotNull);
      expect(s.itemByName('Wallet'), isNull);
      expect(s.listById('daily')!.items, contains('Dompet'));

      // Back on Tag details (Dompet) — wait for the "Item updated." snackbar to clear
      expect(find.text('Dompet'), findsWidgets);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, -1200));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('REMOVE ITEM'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('REMOVE ITEM'));
      await tester.pumpAndSettle();
      expect(find.text('REMOVE'), findsOneWidget); // confirmation dialog
      expect(s.itemByName('Dompet'), isNotNull); // not deleted yet
      await tester.tap(find.text('REMOVE'));
      await tester.pumpAndSettle();
      expect(s.itemByName('Dompet'), isNull);
    });
  });

  group('Item detail', () {
    testWidgets('has an EDIT ITEM button that opens the edit form', (WidgetTester tester) async {
      _phone(tester);
      final AppState s = _state();
      addTearDown(s.dispose);
      await _pump(tester, s, ItemDetailScreen(state: s, itemName: 'Charger'));
      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.text('EDIT ITEM'), findsOneWidget);
      await tester.tap(find.text('EDIT ITEM'));
      await tester.pumpAndSettle();
      expect(find.text('Edit item'), findsOneWidget);
    });
  });
}
