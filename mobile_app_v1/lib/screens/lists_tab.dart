import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'all_items_screen.dart';
import 'list_detail_screen.dart';

/// Tab 2 — packing lists (v5 screen "5a · Senarai packing").
class ListsTab extends StatelessWidget {
  const ListsTab({super.key, required this.state});

  final AppState state;

  Future<void> _newList(BuildContext context) async {
    final TextEditingController ctl = TextEditingController();
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(state.t('lists.newTitle'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        content: TextField(
          controller: ctl,
          autofocus: true,
          decoration: InputDecoration(hintText: state.t('form.nameHint')),
          onSubmitted: (String v) => Navigator.pop(ctx, v),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(state.t('cancel'), style: const TextStyle(color: BS.ink2, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctl.text),
            child: Text(state.t('save'), style: const TextStyle(color: BS.accent, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (name != null && name.trim().isNotEmpty && context.mounted) {
      final PackingList l = state.addList(name);
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ListDetailScreen(state: state, listId: l.id)),
      );
    }
    ctl.dispose();
  }

  String _footer(PackingList l) {
    final DateTime? used = l.lastUsed;
    if (!l.active) {
      if (used == null) return state.t('lists.inactive');
      return state.t('lists.muted', args: <String, String>{'date': L.dayMonth(used, state.lang)});
    }
    if (used == null) return '';
    final DateTime now = state.now;
    final bool today = used.year == now.year && used.month == now.month && used.day == now.day;
    if (today) {
      return state.t('lists.lastUsed', args: <String, String>{
        'time': '${L.clock(used)} ${L.dayWord(used, state.lang, now: now)}',
      });
    }
    return state.t('lists.updated', args: <String, String>{'date': L.dayMonth(used, state.lang)});
  }

  @override
  Widget build(BuildContext context) {
    final int active = state.lists.where((PackingList l) => l.active).length;
    final int totalItems = state.lists.fold<int>(0, (int a, PackingList l) => a + l.items.length);
    return Stack(
      children: <Widget>[
        ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: <Widget>[
            ScreenHeader(
              title: state.t('lists.title'),
              subtitle: state.t('lists.sub', args: <String, String>{'a': '$active', 'b': '$totalItems'}),
              titleSize: 34,
            ),
            const SizedBox(height: 8),
            PillButton(
              label: state.t('allItems.open', args: <String, String>{'n': '${state.totalCount}'}),
              primary: false,
              height: 44,
              fontSize: 12,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => AllItemsScreen(state: state)),
              ),
            ),
            const SizedBox(height: 12),
            for (final PackingList l in state.lists) ...<Widget>[
              GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => ListDetailScreen(state: state, listId: l.id)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                state.listShortTitle(l),
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: BS.ink),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                state.t('lists.itemsN', args: <String, String>{'n': '${l.items.length}'}),
                                style: const TextStyle(fontSize: 11, color: BS.ink2),
                              ),
                            ],
                          ),
                        ),
                        l.active
                            ? PillTag.ok(state.t('lists.active'))
                            : PillTag.grey(state.t('lists.inactive')),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final MapEntry<String, int> e in state.listCategoryCounts(l).entries)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                            decoration: BoxDecoration(
                              color: BS.cardSoft,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: BS.chipBorder, width: 1),
                            ),
                            child: Text(
                              '${L.categoryLabel(e.key, state.lang)} ${e.value}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.ink2),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(_footer(l), style: const TextStyle(fontSize: 11, color: BS.ink2)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 2),
            PillButton(
              label: state.t('lists.new'),
              height: 48,
              onTap: () => _newList(context),
            ),
          ],
        ),
        const Sparkles(),
      ],
    );
  }
}
