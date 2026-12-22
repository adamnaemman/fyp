import 'package:bagsense_app/models/inventory_round.dart';
import 'package:bagsense_app/models/item.dart';
import 'package:bagsense_app/screens/assistant_screen.dart';
import 'package:bagsense_app/services/app_prefs.dart';
import 'package:bagsense_app/services/assistant_relay.dart';
import 'package:bagsense_app/services/assistant_service.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:bagsense_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

class _FakeRelay extends AssistantRelay {
  _FakeRelay({this.error = 'network'});

  final String? error;
  final List<Map<String, dynamic>> calls = <Map<String, dynamic>>[];

  @override
  Future<String> chat({
    required String question,
    required Map<String, dynamic> context,
    required String lang,
  }) async {
    calls.add(<String, dynamic>{'question': question, 'context': context, 'lang': lang});
    if (error != null) throw AssistantRelayException(error!);
    return '';
  }
}

AppState _state({AppPrefs? prefs}) => AppState(
      service: MockBleService(),
      clock: () => DateTime(2026, 12, 22, 14, 41),
      permissions: FakePermissionService(),
      location: FakeLocationService(),
      prefs: prefs,
    );

Future<({AssistantService svc, _FakeRelay relay})> _svc(AppState s) async {
  final _FakeRelay relay = _FakeRelay(error: 'network'); // offline mode
  return (svc: AssistantService(state: s, relay: relay), relay: relay);
}

void main() {
  group('F7 intents — five sample questions, answered from the local database', () {
    test('1) "What is missing?"', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      final ({AssistantService svc, _FakeRelay relay}) f = await _svc(s);
      final AssistantReply r = await f.svc.send('What is missing?');
      expect(r.offline, isTrue);
      expect(r.text, contains('2 missing from the bag'));
      expect(r.text, contains('Wallet'));
      expect(r.text, contains('Notebook'));
      expect(r.cardKind, 'missing');
      expect((f.relay.calls.single['context'] as Map<String, dynamic>)['tool'], 'getMissingItems');
      // Offline: the answer came from the phone data, not the AI service.
      expect(r.text, contains('(Offline'));
    });

    test('2) "Where is Wallet?"', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      final ({AssistantService svc, _FakeRelay relay}) f = await _svc(s);
      final AssistantReply r = await f.svc.send('Where is Wallet?');
      expect(r.text, contains('Wallet is not in the bag.'));
      expect(r.cardKind, 'item');
      expect((f.relay.calls.single['context'] as Map<String, dynamic>)['tool'], 'findItem');
    });

    test("3) \"What's in pocket A?\"", () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      final ({AssistantService svc, _FakeRelay relay}) f = await _svc(s);
      final AssistantReply r = await f.svc.send("What's in pocket A?");
      expect(r.text, contains('Pocket A: Wallet (missing), Keys.'));
      expect(r.cardKind, 'pocket');
      expect(r.cardItem, 'A');
      final Map<String, dynamic> ctx = f.relay.calls.single['context'] as Map<String, dynamic>;
      expect(ctx['tool'], 'getPocketContents');
      expect(ctx['pocket'], 'A');
      expect((ctx['items'] as List<dynamic>).length, 2);
    });

    test('4) "How many items are present?"', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      final ({AssistantService svc, _FakeRelay relay}) f = await _svc(s);
      final AssistantReply r = await f.svc.send('How many items are present?');
      expect(r.text, contains('4 of 6 items are present, 2 missing.'));
      expect(r.text, contains('Last scan: 5 h ago.'));
      final Map<String, dynamic> ctx = f.relay.calls.single['context'] as Map<String, dynamic>;
      expect(ctx['tool'], 'getCounts');
      expect(ctx['presentCount'], 4);
      expect(ctx['missingCount'], 2);
      expect(ctx['totalCount'], 6);
    });

    test('5) "Which list is active?"', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      final ({AssistantService svc, _FakeRelay relay}) f = await _svc(s);
      final AssistantReply r = await f.svc.send('Which list is active?');
      expect(r.text, contains('Active list: Daily · 4/6 present.'));
      expect(r.cardKind, 'list');
      expect(r.cardList, 'daily');
      final Map<String, dynamic> ctx = f.relay.calls.single['context'] as Map<String, dynamic>;
      expect(ctx['tool'], 'getPackingList');
      expect(ctx['activeList'], isTrue);
    });

    test('bonus: "When was the last scan?" still uses getRecentScans (scan history)', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      final ({AssistantService svc, _FakeRelay relay}) f = await _svc(s);
      final AssistantReply r = await f.svc.send('When was the last scan?');
      expect(r.text, contains('No scan records yet.'));
      expect((f.relay.calls.single['context'] as Map<String, dynamic>)['tool'], 'getRecentScans');
    });

    test('BM intents work too', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      s.setLanguage('BM');
      final ({AssistantService svc, _FakeRelay relay}) f = await _svc(s);
      final AssistantReply r = await f.svc.send('Apa dalam poket A?');
      expect(r.text, contains('Poket A: Wallet (tiada), Keys.'));
      final AssistantReply r2 = await f.svc.send('Berapa barang ada?');
      expect(r2.text, contains('4 daripada 6 barang ada, 2 tiada.'));
    });
  });

  group('F7 out-of-scope', () {
    test('fixed message + 3 tappable example questions, model NOT called', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      final ({AssistantService svc, _FakeRelay relay}) f = await _svc(s);
      final AssistantReply r = await f.svc.send('Tell me a joke');
      expect(f.relay.calls, isEmpty);
      expect(r.text, 'I can help with your bag, items and app features.');
      expect(r.suggestions, <String>[
        'What is missing?',
        'Where is Wallet?',
        'What is in the Daily list?',
      ]);
      expect(r.offline, isTrue);
    });

    test('out-of-scope in BM', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      s.setLanguage('BM');
      final ({AssistantService svc, _FakeRelay relay}) f = await _svc(s);
      final AssistantReply r = await f.svc.send('Cerita lawak');
      expect(f.relay.calls, isEmpty);
      expect(r.text, 'Saya boleh bantu tentang beg, barang dan ciri app anda.');
      expect(r.suggestions, <String>['Apa yang hilang?', 'Di mana Wallet?', 'Senarai Daily ada apa?']);
    });

    test('invented-place question is not sent to the model (never invents)', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      final ({AssistantService svc, _FakeRelay relay}) f = await _svc(s);
      final AssistantReply r = await f.svc.send('Where was the bag at 4 pm yesterday?');
      expect(f.relay.calls, isEmpty);
      expect(r.text, 'I can help with your bag, items and app features.');
      expect(r.suggestions, hasLength(3));
    });
  });

  group('F7 offline glossary (works without internet, EN + BM)', () {
    test('EN glossary topics are answered locally without calling the model', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      final ({AssistantService svc, _FakeRelay relay}) f = await _svc(s);

      final Map<String, String> cases = <String, String>{
        'What is RSSI?': 'RSSI (dBm) is the signal strength',
        "What's the difference between pocket map and GPS?": 'The pocket map shows the pocket',
        'How accurate is GPS?': 'Phone GPS is usually',
        'What is simulator mode?': 'Simulator mode uses fake data',
        'How do I add an item?': 'Open the Bag tab',
      };
      for (final MapEntry<String, String> e in cases.entries) {
        final AssistantReply r = await f.svc.send(e.key);
        expect(r.text, contains(e.value), reason: e.key);
        expect(r.offline, isTrue, reason: e.key);
        expect(r.cardKind, isNull, reason: e.key);
      }
      expect(f.relay.calls, isEmpty); // nothing went to the AI service
    });

    test('BM glossary topics are answered locally', () async {
      final AppState s = _state();
      addTearDown(s.dispose);
      s.setLanguage('BM');
      final ({AssistantService svc, _FakeRelay relay}) f = await _svc(s);

      expect((await f.svc.send('Apa itu RSSI?')).text, contains('RSSI (dBm) ialah kekuatan isyarat'));
      expect((await f.svc.send('Apa beza peta poket dan GPS?')).text, startsWith('Peta poket menunjukkan'));
      expect((await f.svc.send('Kenapa GPS kurang tepat?')).text, contains('Mod Anggaran (Approximate)'));
      expect((await f.svc.send('Apa itu mod simulator?')).text, contains('Mod Simulator guna data palsu'));
      expect((await f.svc.send('Macam mana nak tambah barang?')).text, contains('tekan "+ TAMBAH BARANG"'));
      expect(f.relay.calls, isEmpty);
    });
  });

  group('Assistant screen F7', () {
    testWidgets('out-of-scope reply shows 3 tappable examples; tapping one asks it', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final AppState s = _state();
      addTearDown(s.dispose);
      final AssistantService svc = AssistantService(state: s, relay: _FakeRelay(error: 'network'));
      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: AssistantScreen(state: s, service: svc)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('GOT IT'));
      await tester.pumpAndSettle();

      // Context-aware chips: items are missing → "Where is Wallet?" comes first.
      expect(find.text('Where is Wallet?'), findsWidgets);

      await tester.enterText(find.byType(TextField), 'Tell me a joke');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(find.text('I can help with your bag, items and app features.'), findsOneWidget);
      // The 3 example chips from the reply (bottom row repeats some of them).
      expect(find.text('What is missing?'), findsWidgets);
      expect(find.text('What is in the Daily list?'), findsWidgets);

      // Tap an example chip → it is sent as a question and answered from local data.
      await tester.tap(find.text('What is missing?').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('2 missing from the bag'), findsOneWidget);
    });

    testWidgets('chips follow the data: first chip names the first missing item', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final AppState s = _state();
      addTearDown(s.dispose);
      // Only Notebook missing → first chip should be "Where is Notebook?".
      s.repo.applyRound(InventoryRound(
        timestamp: s.now,
        items: s.items
            .map((Item i) => i.copyWith(present: i.name != 'Notebook'))
            .toList(growable: false),
      ));
      s.dismissAssistantNotice();
      final AssistantService svc = AssistantService(state: s, relay: _FakeRelay(error: 'network'));
      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: AssistantScreen(state: s, service: svc)));
      await tester.pumpAndSettle();

      expect(find.text('Where is Notebook?'), findsOneWidget);
      expect(find.text('Where is Wallet?'), findsNothing);
    });

    testWidgets('dismissing the AI-service notice (GOT IT) is persisted', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final AppPrefs prefs = AppPrefs.memory();
      final AppState s = _state(prefs: prefs);
      addTearDown(s.dispose);
      final AssistantService svc = AssistantService(state: s, relay: _FakeRelay(error: 'network'));

      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: AssistantScreen(state: s, service: svc)));
      await tester.pumpAndSettle();
      expect(find.textContaining('Your messages are sent to an AI service'), findsOneWidget);

      await tester.tap(find.text('GOT IT'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Your messages are sent to an AI service'), findsNothing);
      expect(prefs.assistantNoticeSeen, isTrue);

      // A new screen and a new app state with the same store: no notice again.
      await tester.pumpWidget(MaterialApp(
        key: const ValueKey<String>('second'),
        theme: buildTheme(),
        home: AssistantScreen(state: s, service: svc),
      ));
      await tester.pumpAndSettle();
      expect(find.textContaining('Your messages are sent to an AI service'), findsNothing);

      final AppState next = _state(prefs: prefs);
      addTearDown(next.dispose);
      expect(next.assistantNoticeSeen, isTrue);
    });
  });
}
