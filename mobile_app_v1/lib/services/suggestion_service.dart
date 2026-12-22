import '../models/bagsense_models.dart';
import '../models/inventory_round.dart';
import '../models/item.dart';

/// One suggested item for the "Suggested for you" row (name + category).
class SuggestionCandidate {
  const SuggestionCandidate({required this.name, required this.category});
  final String name;
  final String category;

  @override
  bool operator ==(Object other) =>
      other is SuggestionCandidate && other.name == name && other.category == category;

  @override
  int get hashCode => Object.hash(name, category);

  @override
  String toString() => 'SuggestionCandidate($name, $category)';
}

/// Result of ranking: the chips plus whether the cold-start catalogue was used.
class SuggestionResult {
  const SuggestionResult({required this.items, required this.coldStart});
  final List<SuggestionCandidate> items;

  /// True when there were fewer than [SuggestionService.minHistory] history
  /// records, so the default starter catalogue was returned.
  final bool coldStart;
}

/// F9 — Smart suggestions when adding items (LOCAL ONLY, no network).
///
/// Pure, testable class: takes the bag's history (rounds, lists, log, items)
/// and the current list, and returns up to 5 candidates ranked by how often
/// the item appears across past scans and lists, weighted toward recent use
/// (last [recentDays] days count double), with an optional boost for items
/// often present at the same weekday / time-of-day as now.
///
/// Excluded: items already in the current list, and items the user dismissed.
/// Cold start (fewer than [minHistory] history records): the default catalogue
/// (Wallet, Keys, Phone, Charger, Water bottle, Notebook), label
/// "Popular starter items". Nothing here is ever sent to a server.
class SuggestionService {
  const SuggestionService();

  static const SuggestionService instance = SuggestionService();

  /// Below this many history records the default catalogue is shown.
  static const int minHistory = 5;
  static const int maxResults = 5;
  static const int recentDays = 30;

  /// Default starter catalogue (category keys match [AppState.kCategories]).
  static const List<SuggestionCandidate> defaultCatalogue = <SuggestionCandidate>[
    SuggestionCandidate(name: 'Wallet', category: 'Lain-lain'),
    SuggestionCandidate(name: 'Keys', category: 'Lain-lain'),
    SuggestionCandidate(name: 'Phone', category: 'Elektronik'),
    SuggestionCandidate(name: 'Charger', category: 'Elektronik'),
    SuggestionCandidate(name: 'Water bottle', category: 'Makanan/Minuman'),
    SuggestionCandidate(name: 'Notebook', category: 'Buku'),
  ];

  SuggestionResult suggest({
    required List<Item> items,
    required List<PackingList> lists,
    required List<InventoryRound> rounds,
    required List<LogEntry> log,
    required Set<String> currentListItems,
    required Set<String> dismissed,
    required DateTime now,
  }) {
    final int historyRecords = rounds.length + log.where((LogEntry e) => e.itemName != null).length;
    if (historyRecords < minHistory) {
      final List<SuggestionCandidate> cold = <SuggestionCandidate>[
        for (final SuggestionCandidate c in defaultCatalogue)
          if (!currentListItems.contains(c.name) && !dismissed.contains(c.name)) c,
      ];
      return SuggestionResult(items: cold, coldStart: true);
    }

    // Candidate pool: every known item name, with the best category we know.
    final Map<String, String> categoryOf = <String, String>{};
    for (final SuggestionCandidate c in defaultCatalogue) {
      categoryOf[c.name] = c.category;
    }
    for (final Item i in items) {
      categoryOf[i.name] = i.category;
    }

    final Map<String, double> scores = <String, double>{};
    double recency(DateTime t) => now.difference(t).inDays <= recentDays ? 2.0 : 1.0;

    // Past scans: every round where the item was present counts, doubled when
    // the round is within the last 30 days. Same weekday + time-of-day as now
    // adds a small boost ("often present at this weekday/time").
    for (final InventoryRound r in rounds) {
      for (final Item i in r.items) {
        if (!i.present) continue;
        double add = recency(r.timestamp);
        if (r.timestamp.weekday == now.weekday && (r.timestamp.hour - now.hour).abs() <= 2) {
          add += 1.0;
        }
        scores[i.name] = (scores[i.name] ?? 0) + add;
        categoryOf.putIfAbsent(i.name, () => i.category);
      }
    }

    // Packing lists the item belongs to (weighted by how recently the list was
    // used).
    for (final PackingList l in lists) {
      for (final String name in l.items) {
        final double add = 1.0 + (l.lastUsed != null ? recency(l.lastUsed!) : 0);
        scores[name] = (scores[name] ?? 0) + add;
      }
    }

    // Activity log entries mentioning the item (added / missing / moved).
    for (final LogEntry e in log) {
      final String? name = e.itemName;
      if (name == null || name.isEmpty) continue;
      scores[name] = (scores[name] ?? 0) + 0.5 * recency(e.time);
    }

    // Items last seen recently get a small nudge too.
    for (final Item i in items) {
      if (i.lastSeen == null) continue;
      scores[i.name] = (scores[i.name] ?? 0) + 0.25 * recency(i.lastSeen!);
    }

    final List<MapEntry<String, double>> ranked = scores.entries
        .where((MapEntry<String, double> e) =>
            !currentListItems.contains(e.key) && !dismissed.contains(e.key))
        .toList()
      ..sort((MapEntry<String, double> a, MapEntry<String, double> b) {
        final int c = b.value.compareTo(a.value);
        return c != 0 ? c : a.key.compareTo(b.key);
      });

    final List<SuggestionCandidate> out = <SuggestionCandidate>[
      for (final MapEntry<String, double> e in ranked.take(maxResults))
        SuggestionCandidate(name: e.key, category: categoryOf[e.key] ?? 'Lain-lain'),
    ];
    return SuggestionResult(items: out, coldStart: false);
  }
}
