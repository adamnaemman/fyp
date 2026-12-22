import '../l10n.dart';
import '../models/inventory_round.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import 'assistant_relay.dart';

/// A write action the assistant proposes. It is NEVER applied until the user
/// taps CONFIRM on the confirmation card.
class AssistantAction {
  const AssistantAction.addToList({required this.itemName, required String this.listId}) : type = 'addToList', pocket = null;
  const AssistantAction.movePocket({required this.itemName, required String this.pocket})
      : type = 'movePocket',
        listId = null;

  final String type;
  final String itemName;
  final String? listId;
  final String? pocket;

  /// Applies the change to the app state (called from the CONFIRM button).
  void apply(AppState state) {
    if (type == 'addToList') {
      final PackingList? l = state.listById(listId ?? '');
      if (l != null && !l.items.contains(itemName) && state.itemByName(itemName) != null) {
        state.toggleListItem(l.id, itemName);
      }
    } else if (type == 'movePocket' && pocket != null) {
      state.changePocket(itemName, pocket!);
    }
  }
}

/// What the assistant replies with: text + optional data card + optional
/// pending write action (confirmation card).
class AssistantReply {
  const AssistantReply({
    required this.text,
    this.cardKind,
    this.cardItem,
    this.cardList,
    this.pending,
    this.suggestions = const <String>[],
    this.offline = false,
  });

  final String text;

  /// 'missing' | 'location' | 'item' | 'list' | 'scans' | 'pocket' | null
  final String? cardKind;
  final String? cardItem;
  final String? cardList;
  final AssistantAction? pending;

  /// Tappable example questions (out-of-scope replies).
  final List<String> suggestions;

  /// True when the phone answered locally (relay unavailable).
  final bool offline;
}

class _Plan {
  _Plan({
    required this.context,
    required this.localAnswer,
    this.cardKind,
    this.cardItem,
    this.cardList,
    this.pending,
    this.suggestions = const <String>[],
    this.refused = false,
  });

  final Map<String, dynamic> context;
  final String localAnswer;
  final String? cardKind;
  final String? cardItem;
  final String? cardList;
  final AssistantAction? pending;
  final List<String> suggestions;
  final bool refused;
}

/// "BagSense Assistant" — ONE assistant that answers from the phone's data
/// through tools run on the phone:
/// * getMissingItems, findItem(name), getPackingList(name), getLastSeen(item),
///   getRecentScans
/// * write tools (addToList, movePocket) only produce a confirmation card.
/// * It never deletes, never invents data, and never sends coordinates to the
///   model (the location card is rendered on the phone).
class AssistantService {
  AssistantService({required this.state, AssistantRelay? relay}) : relay = relay ?? AssistantRelay();

  final AppState state;
  final AssistantRelay relay;

  static const int kMaxInput = 500;
  static const int kDailyLimit = 60;

  int _dayCount = 0;
  String _dayKey = '';

  // ------------------------------------------------------------- text helpers
  String _t(String key, [Map<String, String>? args]) => state.t(key, args: args);
  bool get _bm => state.lang == L.bm;

  String _scanAge() {
    final DateTime? at = state.lastSync;
    if (at == null) return _t('assistant.noScan');
    final int mins = state.now.difference(at).inMinutes;
    if (mins <= 0) return _t('assistant.ageNow');
    if (mins < 60) return _t('assistant.ageMin', <String, String>{'n': '$mins'});
    final int hours = mins ~/ 60;
    if (hours < 24) return _t('assistant.ageHour', <String, String>{'n': '$hours'});
    return _t('assistant.ageDay', <String, String>{'n': '${hours ~/ 24}'});
  }

  Item? _itemInText(String lower) {
    Item? best;
    for (final Item i in state.items) {
      if (lower.contains(i.name.toLowerCase())) {
        if (best == null || i.name.length > best.name.length) best = i;
      }
    }
    return best;
  }

  PackingList? _listInText(String lower) {
    for (final PackingList l in state.lists) {
      final List<String> needles = <String>[
        l.name.toLowerCase(),
        state.listShortTitle(l).toLowerCase(),
        if (l.key != null) l.key!.toLowerCase(),
      ];
      for (final String n in needles) {
        if (n.isNotEmpty && lower.contains(n)) return l;
      }
    }
    // friendly aliases
    if (lower.contains('harian')) return state.listById('daily');
    if (lower.contains('kelas') || lower.contains('class')) return state.listById('class');
    if (lower.contains('perjalanan') || lower.contains('trip')) return state.listById('trip');
    return null;
  }

  // ------------------------------------------------------------- tools
  Map<String, dynamic> getMissingItems() {
    final List<Item> missing = state.missingItems;
    return <String, dynamic>{
      'tool': 'getMissingItems',
      'missing': missing.map((Item i) => <String, dynamic>{'name': i.name, 'pocket': i.pocket}).toList(),
      'missingCount': missing.length,
      'presentCount': state.presentCount,
      'totalCount': state.totalCount,
      'lastScan': _scanAge(),
    };
  }

  Map<String, dynamic>? findItem(String name) {
    final Item? i = state.itemByName(name);
    if (i == null) return null;
    return <String, dynamic>{
      'tool': 'findItem',
      'name': i.name,
      'pocket': i.pocket,
      'present': i.present,
      'category': i.category,
      'rssi': i.lastRssi,
    };
  }

  Map<String, dynamic>? getPackingList(String? nameOrId) {
    PackingList? l;
    if (nameOrId != null) l = state.listById(nameOrId);
    l ??= state.activeList;
    if (l == null) return null;
    final List<Item> items = state.itemsOfList(l);
    return <String, dynamic>{
      'tool': 'getPackingList',
      'listId': l.id,
      'listName': state.listShortTitle(l),
      'items': items
          .map((Item i) => <String, dynamic>{'name': i.name, 'pocket': i.pocket, 'present': i.present})
          .toList(),
      'presentCount': items.where((Item i) => i.present).length,
      'totalCount': items.length,
    };
  }

  /// Last-seen checkpoint WITHOUT coordinates (place/accuracy/time only).
  Map<String, dynamic>? getLastSeen(String name) {
    final Item? i = state.itemByName(name);
    if (i == null) return null;
    final LastSeenLocation? cp = state.lastSeenFor(name);
    return <String, dynamic>{
      'tool': 'getLastSeen',
      'name': name,
      'hasCheckpoint': cp != null,
      'place': cp?.shortPlace,
      'accuracyM': cp?.accuracyM,
      'approximate': cp?.approximate ?? false,
      'time': cp == null ? null : L.clock(cp.time),
      'note': cp == null
          ? (_bm ? 'tiada checkpoint GPS' : 'no GPS checkpoint')
          : (state.locationUnavailable ? (_bm ? 'lokasi tidak tersedia' : 'location unavailable') : null),
      'present': i.present,
    };
  }

  Map<String, dynamic> getRecentScans() {
    final List<Map<String, dynamic>> scans = <Map<String, dynamic>>[];
    for (final InventoryRound r in state.rounds.take(3)) {
      scans.add(<String, dynamic>{
        'time': L.clock(r.timestamp),
        'present': r.presentCount,
        'total': r.totalCount,
        'missing': r.missingItems.map((Item i) => i.name).toList(),
      });
    }
    return <String, dynamic>{
      'tool': 'getRecentScans',
      'lastScan': _scanAge(),
      'scans': scans,
    };
  }

  /// Contents of one pocket (A/B/C) from the local repository.
  Map<String, dynamic> getPocketContents(String pocket) {
    final List<Item> items = state.itemsInPocket(pocket);
    return <String, dynamic>{
      'tool': 'getPocketContents',
      'pocket': pocket,
      'items': items.map((Item i) => <String, dynamic>{'name': i.name, 'present': i.present}).toList(),
      'presentCount': items.where((Item i) => i.present).length,
      'totalCount': items.length,
    };
  }

  /// Present / missing counts from the local repository.
  Map<String, dynamic> getCounts() => <String, dynamic>{
        'tool': 'getCounts',
        'presentCount': state.presentCount,
        'missingCount': state.missingItems.length,
        'totalCount': state.totalCount,
        'lastScan': _scanAge(),
      };

  // ------------------------------------------------------------- planner
  /// Out-of-scope reply: fixed message + 3 tappable example questions.
  /// The model is NOT called, so it cannot invent anything.
  _Plan _unknown() => _Plan(
        context: <String, dynamic>{'tool': 'none'},
        localAnswer: _t('assistant.outOfScope'),
        suggestions: <String>[
          _t('assistant.q1'),
          _t('assistant.q2'),
          _t('assistant.q3'),
        ],
        refused: true,
      );

  /// Offline glossary (EN + BM): answered from the local strings, never the model.
  static final RegExp _glossaryCue = RegExp(
    r"\b(what\s+is|what\s+are|whats|what's|what\s+does|explain|mean|means|why|how\s+do\s+i|how\s+to|how\s+does|difference|different|apa\s+itu|apakah|maksud|terangkan|jelaskan|kenapa|beza|macam\s+mana|bagaimana)\b",
  );

  _Plan? _glossary(String lower) {
    final bool topicWord = RegExp(r'\b(accuracy|accurate|akurasi|ketepatan|rssi|dbm|simulator)\b').hasMatch(lower);
    if (!_glossaryCue.hasMatch(lower) && !topicWord) return null;
    String? key;
    if (RegExp(r'\b(rssi|dbm|signal\s+strength|kekuatan\s+isyarat)\b').hasMatch(lower)) {
      key = 'glossary.rssi';
    } else if (RegExp(r'\b(accuracy|accurate|akurasi|ketepatan|berapa\s+tepat)\b').hasMatch(lower) ||
        ((lower.contains('gps') || lower.contains('location') || lower.contains('lokasi')) &&
            RegExp(r'\b(exact|tepat|off|error|sasar|limit|had)\b').hasMatch(lower))) {
      key = 'glossary.accuracy';
    } else if ((lower.contains('pocket') || lower.contains('poket')) &&
        (lower.contains('gps') ||
            lower.contains('map') ||
            lower.contains('peta') ||
            lower.contains('location') ||
            lower.contains('lokasi'))) {
      key = 'glossary.pocketGps';
    } else if (RegExp(r'\b(simulator|simulasi|mock|hardware|perkakasan|real\s+device|peranti\s+sebenar)\b')
        .hasMatch(lower)) {
      key = 'glossary.simulator';
    } else if (RegExp(
      r'(\badd\s+(an?\s+)?item\b|\btambah\s+barang\b|(how\s+to|how\s+do\s+i|macam\s+mana|bagaimana).*(add|tambah)|(add|tambah).*(how\s+to|macam\s+mana))',
    ).hasMatch(lower)) {
      key = 'glossary.addItem';
    }
    if (key == null) return null;
    return _Plan(
      context: <String, dynamic>{'tool': 'glossary', 'topic': key},
      localAnswer: _t(key),
      refused: true, // offline glossary: local answer, no model call
    );
  }

  String _pocketLabel(String p) => state.t('pocket.$p.short');

  _Plan _plan(String text) {
    final String lower = text.toLowerCase();

    // 1) Delete intent — the assistant never deletes.
    final bool deleteWord = RegExp(r'\b(delete|remove|buang|padam|hapus)\b').hasMatch(lower);
    if (deleteWord) {
      return _Plan(
        context: <String, dynamic>{'tool': 'refused', 'reason': 'delete'},
        localAnswer: _t('assistant.noDelete'),
        refused: true,
      );
    }

    // 1b) Offline glossary (EN + BM): local answer only, no model call.
    final _Plan? gloss = _glossary(lower);
    if (gloss != null) return gloss;

    // 2) Write intents → confirmation card only (never applied directly).
    final bool moveWord =
        RegExp(r'\b(move|pindah|pindahkan|alih|tukar\s+poket|change\s+pocket)\b').hasMatch(lower);
    final RegExp pocketRe = RegExp(r'\b(?:pocket|poket)\s*([abc])\b');
    final Match? pm = pocketRe.firstMatch(lower);
    if (moveWord) {
      final Item? item = _itemInText(lower);
      if (item == null) return _unknown();
      String? pocket = pm?.group(1)?.toUpperCase();
      if (pocket == null) {
        if (lower.contains('utama') || lower.contains('main')) pocket = 'A';
        if (lower.contains('depan') || lower.contains('front')) pocket = 'B';
        if (lower.contains('sisi') || lower.contains('side')) pocket = 'C';
      }
      if (pocket == null) return _unknown();
      final AssistantAction action = AssistantAction.movePocket(itemName: item.name, pocket: pocket);
      return _Plan(
        context: <String, dynamic>{'tool': 'movePocket', 'item': item.name, 'pocket': pocket, 'currentPocket': item.pocket},
        localAnswer: _t('assistant.confirmMove', <String, String>{'name': item.name, 'pocket': pocket}),
        pending: action,
      );
    }

    final bool addWord =
        RegExp(r'\b(add|tambah|tambahkan|masukkan|masukke|include)\b').hasMatch(lower);
    if (addWord) {
      final Item? item = _itemInText(lower);
      if (item == null) return _unknown();
      final PackingList? list = _listInText(lower) ?? state.activeList;
      if (list == null) return _unknown();
      if (list.items.contains(item.name)) {
        return _Plan(
          context: <String, dynamic>{'tool': 'addToList', 'item': item.name, 'list': state.listShortTitle(list), 'alreadyInList': true},
          localAnswer: _t('assistant.alreadyInList', <String, String>{
            'name': item.name,
            'list': state.listShortTitle(list),
          }),
          cardKind: 'list',
          cardList: list.id,
          refused: true, // deterministic answer, no model call needed
        );
      }
      return _Plan(
        context: <String, dynamic>{'tool': 'addToList', 'item': item.name, 'list': state.listShortTitle(list)},
        localAnswer: _t('assistant.confirmAdd', <String, String>{
          'name': item.name,
          'list': state.listShortTitle(list),
        }),
        pending: AssistantAction.addToList(itemName: item.name, listId: list.id),
      );
    }

    // 3) Read tools.
    // 3a0) what's inside a pocket (e.g. "What's in pocket A?")
    if (pm != null &&
        RegExp(r"\b(what|whats|what's|apa|dalam|in|inside|isinya|contents?|ada)\b").hasMatch(lower)) {
      final String pocket = pm.group(1)!.toUpperCase();
      final List<Item> inPocket = state.itemsInPocket(pocket);
      final _Plan plan = _Plan(
        context: getPocketContents(pocket),
        localAnswer: '',
        cardKind: 'pocket',
        cardItem: pocket,
      );
      if (inPocket.isEmpty) {
        return _Plan(
          context: plan.context,
          localAnswer: _t('assistant.pocketEmpty', <String, String>{'pocket': pocket}),
          cardKind: 'pocket',
          cardItem: pocket,
        );
      }
      final String names = inPocket
          .map((Item i) => i.present
              ? i.name
              : _t('assistant.pocketMissing', <String, String>{'name': i.name}))
          .join(', ');
      return _Plan(
        context: plan.context,
        localAnswer: _t('assistant.pocketSummary', <String, String>{'pocket': pocket, 'names': names}),
        cardKind: 'pocket',
        cardItem: pocket,
      );
    }

    // 3a1) count present / missing (e.g. "How many items are present?")
    if (RegExp(r'\b(how\s+many|count|berapa|jumlah)\b').hasMatch(lower)) {
      final int present = state.presentCount;
      final int total = state.totalCount;
      final int miss = state.missingItems.length;
      return _Plan(
        context: getCounts(),
        localAnswer: '${_t('assistant.counts', <String, String>{
              'a': '$present',
              'b': '$total',
              'm': '$miss',
            })} ${_t('assistant.scanAge', <String, String>{'age': _scanAge()})}',
      );
    }

    // 3a2) active packing list (e.g. "Which list is active?")
    if (RegExp(r'\b(active|aktif)\b').hasMatch(lower) &&
        RegExp(r'\b(list|senarai)\b').hasMatch(lower)) {
      final PackingList? list = state.activeList;
      if (list == null) return _unknown();
      final List<Item> items = state.itemsOfList(list);
      final Map<String, dynamic> ctx = getPackingList(list.id)!;
      ctx['activeList'] = true;
      return _Plan(
        context: ctx,
        localAnswer: _t('assistant.activeList', <String, String>{
          'list': state.listShortTitle(list),
          'a': '${items.where((Item i) => i.present).length}',
          'b': '${items.length}',
        }),
        cardKind: 'list',
        cardList: list.id,
      );
    }

    // 3a) missing items
    if (RegExp(r'\b(hilang|missing|tiada|absent|gone)\b').hasMatch(lower) ||
        lower.contains('what is missing') ||
        lower.contains('apa yang hilang') ||
        lower.contains('tak ada') ||
        lower.contains('mana yang tiada')) {
      final Map<String, dynamic> ctx = getMissingItems();
      final List<Item> missing = state.missingItems;
      final String body = missing.isEmpty
          ? _t('assistant.missingNone', <String, String>{'n': '${state.totalCount}'})
          : _t('assistant.missingList', <String, String>{
              'n': '${missing.length}',
              'names': missing
                  .map((Item i) => '${i.name} (${_pocketLabel(i.pocket)})')
                  .join(', '),
            });
      return _Plan(
        context: ctx,
        localAnswer: '$body ${_t('assistant.scanAge', <String, String>{'age': _scanAge()})}',
        cardKind: 'missing',
      );
    }

    // 3b) recent scans
    if (RegExp(r'\b(sejarah|history|recent|imbasan\s+terakhir|last\s+scan|scan\s+history)\b').hasMatch(lower) ||
        RegExp(r'\b(bila|when)\b.*\b(scan|imbas)\b').hasMatch(lower)) {
      final Map<String, dynamic> ctx = getRecentScans();
      if (state.rounds.isEmpty) {
        return _Plan(
          context: ctx,
          localAnswer: _t('assistant.recentNone'),
          cardKind: 'scans',
        );
      }
      final InventoryRound last = state.rounds.first;
      final String miss = last.missingItems.isEmpty
          ? ''
          : _t('assistant.scansMissing', <String, String>{
              'names': last.missingItems.map((Item i) => i.name).join(', '),
            });
      return _Plan(
        context: ctx,
        localAnswer: '${_t('assistant.scansSummary', <String, String>{
              'age': _scanAge(),
              'a': '${last.presentCount}',
              'b': '${last.totalCount}',
              'miss': miss,
            })}.',
        cardKind: 'scans',
      );
    }

    // 3c) last seen / last location of an item
    final bool lastSeenWord = RegExp(
      r'\b(last\s+seen|last\s+location|terakhir|terkahir|where\s+was|bila\s+kali\s+terakhir|lokasi\s+terakhir)\b',
    ).hasMatch(lower);
    if (lastSeenWord) {
      final Item? item = _itemInText(lower);
      if (item == null) return _unknown();
      final Map<String, dynamic> ctx = getLastSeen(item.name)!;
      final LastSeenLocation? cp = state.lastSeenFor(item.name);
      String answer;
      if (cp != null) {
        final String when = '${L.clock(cp.time)} ${L.dayPart(cp.time, state.lang)}';
        answer = _t('assistant.lastSeen', <String, String>{
          'name': item.name,
          'place': cp.shortPlace,
          'time': when,
          'm': '${cp.accuracyM}',
        });
        if (cp.approximate) answer = '$answer ${_t('assistant.lastSeenApprox')}';
      } else if (state.locationUnavailable) {
        answer = _t('assistant.lastSeenUnavailable', <String, String>{'name': item.name});
      } else {
        answer = _t('assistant.lastSeenNone', <String, String>{'name': item.name});
      }
      return _Plan(context: ctx, localAnswer: answer, cardKind: 'location', cardItem: item.name);
    }

    // 3d) packing list contents
    if (RegExp(r'\b(senarai|list|packing|bawa|bring|prepare)\b').hasMatch(lower)) {
      final PackingList? list = _listInText(lower) ?? state.activeList;
      if (list == null) return _unknown();
      final Map<String, dynamic> ctx = getPackingList(list.id)!;
      final List<Item> items = state.itemsOfList(list);
      final String detail = items.isEmpty
          ? (_bm ? 'kosong' : 'empty')
          : items
              .map((Item i) => i.present
                  ? '${i.name} (${_pocketLabel(i.pocket)})'
                  : '${i.name} (${_pocketLabel(i.pocket)} · ${_t('checklist.missing')})')
              .join(', ');
      return _Plan(
        context: ctx,
        localAnswer: '${_t('assistant.listSummary', <String, String>{
              'list': state.listShortTitle(list),
              'a': '${items.where((Item i) => i.present).length}',
              'b': '${items.length}',
              'detail': detail,
            })}.',
        cardKind: 'list',
        cardList: list.id,
      );
    }

    // 3e) find item / where is X
    if (RegExp(r'\b(where|mana|cari|find|locate|signal|isyarat)\b').hasMatch(lower)) {
      final Item? item = _itemInText(lower);
      if (item == null) return _unknown();
      final Map<String, dynamic> ctx = findItem(item.name)!;
      String answer;
      if (item.present) {
        answer = _t('assistant.itemPresent', <String, String>{
          'name': item.name,
          'pocket': _pocketLabel(item.pocket),
        });
        if (item.lastRssi != null) {
          answer = '$answer ${_t('assistant.itemRssi', <String, String>{'r': '${item.lastRssi}'})}';
        }
        answer = '$answer ${_t('assistant.scanAge', <String, String>{'age': _scanAge()})}';
      } else {
        answer = '${_t('assistant.itemMissing', <String, String>{'name': item.name})} '
            '${_t('assistant.scanAge', <String, String>{'age': _scanAge()})}';
      }
      return _Plan(context: ctx, localAnswer: answer, cardKind: 'item', cardItem: item.name);
    }

    // 4) Nothing matched → do not ask the model (it must never invent data).
    return _unknown();
  }

  // ------------------------------------------------------------- send
  /// Handles one user message. Returns the assistant's reply.
  Future<AssistantReply> send(String rawInput) async {
    final String text = rawInput.trim();
    if (text.isEmpty) return AssistantReply(text: _t('assistant.empty'), offline: true);
    if (text.length > kMaxInput) return AssistantReply(text: _t('assistant.tooLong'), offline: true);

    // Client-side daily limit (the relay has its own limit too).
    final String today = '${state.now.year}-${state.now.month}-${state.now.day}';
    if (today != _dayKey) {
      _dayKey = today;
      _dayCount = 0;
    }
    if (_dayCount >= kDailyLimit) return AssistantReply(text: _t('assistant.limit'), offline: true);
    _dayCount++;

    final _Plan plan = _plan(text);

    // Refused / no tool → never calls the model, deterministic phone answer.
    if (plan.refused && plan.pending == null) {
      return AssistantReply(
        text: plan.localAnswer,
        cardKind: plan.cardKind,
        cardItem: plan.cardItem,
        cardList: plan.cardList,
        suggestions: plan.suggestions,
        offline: true,
      );
    }

    // Write action → confirmation card only; text comes from the phone.
    if (plan.pending != null) {
      return AssistantReply(text: plan.localAnswer, pending: plan.pending, offline: true);
    }

    // Read tool → let the model phrase it from the minimal context; if the
    // relay is offline/failing, answer with the deterministic local text.
    String replyText = plan.localAnswer;
    bool offline = false;
    try {
      final String model = await relay.chat(
        question: text,
        context: plan.context,
        lang: _bm ? 'BM' : 'EN',
      );
      if (model.isNotEmpty) replyText = model;
    } catch (_) {
      offline = true;
      replyText = '${plan.localAnswer} ${_t('assistant.offline')}';
    }
    return AssistantReply(
      text: replyText,
      cardKind: plan.cardKind,
      cardItem: plan.cardItem,
      cardList: plan.cardList,
      suggestions: plan.suggestions,
      offline: offline,
    );
  }
}
