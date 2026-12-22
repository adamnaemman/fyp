import 'package:bagsense_app/models/inventory_round.dart';
import 'package:bagsense_app/models/item.dart';
import 'package:bagsense_app/screens/add_item_chooser.dart';
import 'package:bagsense_app/services/app_prefs.dart';
import 'package:bagsense_app/services/mock_ble_service.dart';
import 'package:bagsense_app/services/permission_service.dart';
import 'package:bagsense_app/services/suggestion_service.dart';
import 'package:bagsense_app/state/app_state.dart';
import 'package:bagsense_app/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Item _item(String name, String cat, {String pocket = 'A', bool present = true}) =>
    Item(id: name, name: name, epc: 'e-$name', pocket: pocket, present: present, category: cat);

InventoryRound _round(DateTime at, List<Item> items) => InventoryRound(timestamp: at, items: items);

void main() {
  final DateTime now = DateTime(2026, 12, 22, 14, 0); // Tuesday 14:00
  const SuggestionService svc = SuggestionService.instance;

  test('cold start: fewer than 5 history records → default catalogue, coldStart true', () {
    final SuggestionResult r = svc.suggest(
      items: const <Item>[],
      lists: const <PackingList>[],
      rounds: const <InventoryRound>[],
      log: <LogEntry>[LogEntry(type: LogType.added, time: now, itemName: 'Umbrella')],
      currentListItems: const <String>{},
      dismissed: const <String>{},
      now: now,
    );
    expect(r.coldStart, isTrue);
    expect(r.items.map((SuggestionCandidate c) => c.name).toList(),
        <String>['Wallet', 'Keys', 'Phone', 'Charger', 'Water bottle', 'Notebook']);
    expect(r.items.firstWhere((SuggestionCandidate c) => c.name == 'Phone').category, 'Elektronik');
    expect(r.items.firstWhere((SuggestionCandidate c) => c.name == 'Notebook').category, 'Buku');
  });

  test('cold start still excludes dismissed items and items in the current list', () {
    final SuggestionResult r = svc.suggest(
      items: const <Item>[],
      lists: const <PackingList>[],
      rounds: const <InventoryRound>[],
      log: const <LogEntry>[],
      currentListItems: const <String>{'Wallet'},
      dismissed: const <String>{'Keys'},
      now: now,
    );
    expect(r.coldStart, isTrue);
    expect(r.items.map((SuggestionCandidate c) => c.name).toList(),
        <String>['Phone', 'Charger', 'Water bottle', 'Notebook']);
  });

  test('ranks frequent items first (history from scans + lists)', () {
    final List<Item> scan = <Item>[
      _item('Water bottle', 'Makanan/Minuman'),
      _item('Phone', 'Elektronik'),
      _item('Charger', 'Elektronik'),
    ];
    // 5 recent rounds, one day ago (not the same weekday → no weekday boost).
    final DateTime at = DateTime(2026, 12, 20, 9, 0);
    final List<InventoryRound> rounds = <InventoryRound>[
      for (int i = 0; i < 4; i++)
        _round(at, <Item>[
          _item('Water bottle', 'Makanan/Minuman'),
          _item('Phone', 'Elektronik'),
          _item('Charger', 'Elektronik', present: i == 0),
        ]),
      _round(at.subtract(const Duration(days: 40)), <Item>[
        _item('Water bottle', 'Makanan/Minuman'),
        _item('Keys', 'Lain-lain'),
      ]),
    ];
    final SuggestionResult r = svc.suggest(
      items: scan,
      lists: const <PackingList>[],
      rounds: rounds,
      log: <LogEntry>[LogEntry(type: LogType.added, time: at, itemName: 'Notebook')],
      currentListItems: const <String>{},
      dismissed: const <String>{},
      now: now,
    );
    expect(r.coldStart, isFalse);
    final List<String> names = r.items.map((SuggestionCandidate c) => c.name).toList();
    // Water bottle and Phone appear in every recent round → top 2.
    expect(names.sublist(0, 2).toSet(), <String>{'Water bottle', 'Phone'});
    // Charger once + Keys once (old) + Notebook once → all ranked below.
    expect(names, contains('Charger'));
    expect(names.length, lessThanOrEqualTo(5));
  });

  test('recent use counts higher than old use (last 30 days count double)', () {
    final DateTime recent = now.subtract(const Duration(days: 2));
    final DateTime old = now.subtract(const Duration(days: 90));
    final List<InventoryRound> rounds = <InventoryRound>[
      // Keys: 4 old rounds (weight 1 each) = 4.0
      for (int i = 0; i < 4; i++) _round(old, <Item>[_item('Keys', 'Lain-lain')]),
      // Phone: 3 recent rounds (weight 2 each) = 6.0
      for (int i = 0; i < 3; i++) _round(recent.subtract(Duration(hours: i)), <Item>[_item('Phone', 'Elektronik')]),
    ];
    final SuggestionResult r = svc.suggest(
      items: const <Item>[],
      lists: const <PackingList>[],
      rounds: rounds,
      log: const <LogEntry>[],
      currentListItems: const <String>{},
      dismissed: const <String>{},
      now: now,
    );
    expect(r.items.first.name, 'Phone');
    expect(r.items[1].name, 'Keys');
  });

  test('excludes items already in the current list', () {
    final List<InventoryRound> rounds = <InventoryRound>[
      for (int i = 0; i < 6; i++)
        _round(now.subtract(Duration(hours: i + 1)), <Item>[
          _item('Phone', 'Elektronik'),
          _item('Wallet', 'Lain-lain'),
          _item('Charger', 'Elektronik'),
        ]),
    ];
    final SuggestionResult r = svc.suggest(
      items: const <Item>[],
      lists: const <PackingList>[],
      rounds: rounds,
      log: const <LogEntry>[],
      currentListItems: const <String>{'Phone'},
      dismissed: const <String>{},
      now: now,
    );
    final List<String> names = r.items.map((SuggestionCandidate c) => c.name).toList();
    expect(names, isNot(contains('Phone')));
    expect(names, containsAll(<String>['Wallet', 'Charger']));
  });

  test('respects dismissals', () {
    final List<InventoryRound> rounds = <InventoryRound>[
      for (int i = 0; i < 6; i++)
        _round(now.subtract(Duration(hours: i + 1)), <Item>[
          _item('Wallet', 'Lain-lain'),
          _item('Charger', 'Elektronik'),
          _item('Keys', 'Lain-lain'),
        ]),
    ];
    final SuggestionResult r = svc.suggest(
      items: const <Item>[],
      lists: const <PackingList>[],
      rounds: rounds,
      log: const <LogEntry>[],
      currentListItems: const <String>{},
      dismissed: const <String>{'Wallet'},
      now: now,
    );
    final List<String> names = r.items.map((SuggestionCandidate c) => c.name).toList();
    expect(names, isNot(contains('Wallet')));
    expect(names, containsAll(<String>['Charger', 'Keys']));
  });

  test('same weekday + time-of-day gives a boost', () {
    final DateTime sameSlot = DateTime(2026, 12, 15, 14, 30); // same weekday/time, 7 days ago
    final DateTime otherSlot = DateTime(2026, 9, 16, 3, 0); // old, different weekday/time
    final List<InventoryRound> rounds = <InventoryRound>[
      // Both items appear 2 times recently; only 'Phone' at this weekday/time.
      _round(sameSlot, <Item>[_item('Phone', 'Elektronik')]),
      _round(sameSlot.subtract(const Duration(days: 7)), <Item>[_item('Phone', 'Elektronik')]),
      _round(otherSlot, <Item>[_item('Keys', 'Lain-lain')]),
      _round(otherSlot.add(const Duration(days: 1)), <Item>[_item('Keys', 'Lain-lain')]),
      _round(otherSlot.add(const Duration(days: 2)), <Item>[_item('Keys', 'Lain-lain')]),
    ];
    final SuggestionResult r = svc.suggest(
      items: const <Item>[],
      lists: const <PackingList>[],
      rounds: rounds,
      log: const <LogEntry>[],
      currentListItems: const <String>{},
      dismissed: const <String>{},
      now: now,
    );
    expect(r.items.first.name, 'Phone');
  });

  test('returns at most 5 candidates', () {
    final List<Item> many = <Item>[
      for (final String n in <String>['A1', 'A2', 'A3', 'A4', 'A5', 'A6', 'A7', 'A8']) _item(n, 'Lain-lain'),
    ];
    final List<InventoryRound> rounds = <InventoryRound>[
      for (int i = 0; i < 6; i++) _round(now.subtract(Duration(hours: i + 1)), many),
    ];
    final SuggestionResult r = svc.suggest(
      items: many,
      lists: const <PackingList>[],
      rounds: rounds,
      log: const <LogEntry>[],
      currentListItems: const <String>{},
      dismissed: const <String>{},
      now: now,
    );
    expect(r.items.length, 5);
  });

  group('Add item screen — Suggested for you', () {
    Future<AppState> pumpChooser(WidgetTester tester, {String? listId, AppPrefs? prefs}) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final AppState s = AppState(
        service: MockBleService(),
        clock: () => now,
        permissions: FakePermissionService(statuses: <AppPerm, PermStatus>{
          AppPerm.nearby: PermStatus.granted,
          AppPerm.location: PermStatus.granted,
        }),
        location: FakeLocationService(),
        prefs: prefs,
      );
      addTearDown(s.dispose);
      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: AddItemChooser(state: s, listId: listId)));
      await tester.pumpAndSettle();
      return s;
    }

    testWidgets('cold start shows the starter catalogue above camera/gallery/manual', (WidgetTester tester) async {
      final AppState s = await pumpChooser(tester, listId: 'class');
      // Morning class list = Phone, Water bottle, Notebook, Charger → remaining:
      expect(find.text('SUGGESTED FOR YOU'), findsOneWidget);
      expect(find.text('Popular starter items'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('suggest-Wallet')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('suggest-Keys')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('suggest-Phone')), findsNothing); // already in the list
      // Camera/gallery/manual remain available below.
      expect(find.text('CAMERA'), findsOneWidget);
      expect(find.text('GALLERY'), findsOneWidget);
      expect(find.text('FILL IN MANUALLY'), findsOneWidget);
      expect(s.suggestionsFor('class').coldStart, isTrue);

      // Tapping a chip pre-fills name + category and opens tag registration (EPC).
      await tester.tap(find.text('Wallet'));
      await tester.pumpAndSettle();
      expect(find.text('TAG EPC'), findsOneWidget);
      expect(find.text('Wallet'), findsWidgets); // name field prefilled
    });

    testWidgets('dismissing a chip removes it and is remembered', (WidgetTester tester) async {
      final AppPrefs prefs = AppPrefs.memory();
      final AppState s = await pumpChooser(tester, listId: 'class', prefs: prefs);
      expect(find.byKey(const ValueKey<String>('suggest-Keys')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('suggest-dismiss-Keys')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('suggest-Keys')), findsNothing);
      expect(prefs.dismissedSuggestions, contains('Keys'));

      // A new state with the same store keeps the dismissal.
      final AppState next = AppState(
        service: MockBleService(),
        clock: () => now,
        permissions: FakePermissionService(statuses: <AppPerm, PermStatus>{AppPerm.location: PermStatus.granted}),
        prefs: prefs,
      );
      addTearDown(next.dispose);
      expect(next.suggestionsFor('class').items.map((SuggestionCandidate c) => c.name), isNot(contains('Keys')));
      expect(s.suggestionsFor('class').items.map((SuggestionCandidate c) => c.name), isNot(contains('Keys')));
    });

    testWidgets('with real history the label becomes "Based on items you often carry"', (WidgetTester tester) async {
      final AppState s = await pumpChooser(tester, listId: 'class');
      // Add 5+ history records via scans (rounds).
      for (int i = 0; i < 5; i++) {
        s.repo.applyRound(InventoryRound(
          timestamp: now.subtract(Duration(hours: i + 1)),
          items: s.items
              .map((Item it) => it.copyWith(present: true, lastSeen: now))
              .toList(growable: false),
        ));
      }
      await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: AddItemChooser(state: s, listId: 'class')));
      await tester.pumpAndSettle();
      expect(find.text('Based on items you often carry'), findsOneWidget);
      expect(find.text('Popular starter items'), findsNothing);
      expect(s.suggestionsFor('class').coldStart, isFalse);
    });
  });
}
