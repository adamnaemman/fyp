import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/confirm_remove.dart';
import 'item_form_screen.dart';
import 'register_tag_screen.dart';

/// v5 screen "5b · Butiran senarai": items grouped by category with switches.
class ListDetailScreen extends StatefulWidget {
  const ListDetailScreen({super.key, required this.state, required this.listId});

  final AppState state;
  final String listId;

  @override
  State<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends State<ListDetailScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    return ListenableBuilder(
      listenable: s,
      builder: (BuildContext ctx, _) {
        final PackingList? list = s.listById(widget.listId);
        if (list == null) {
          return const BgScaffold(child: SizedBox.shrink());
        }
        final List<String> cats = AppState.kCategories
            .where((String c) => s.items.any((Item i) => i.category == c))
            .toList(growable: false);
        final List<String> shown = _filter == 'all' ? cats : <String>[_filter];
        final DateTime? updated = list.lastUsed;
        return BgScaffold(
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: <Widget>[
                  ScreenHeader(
                    title: s.listShortTitle(list),
                    subtitle: s.t('list.sub', args: <String, String>{
                      'n': '${list.items.length}',
                      'time': updated == null ? '—' : '${L.dayMonth(updated, s.lang)} ${L.clock(updated)}',
                    }),
                    onBack: () => Navigator.of(ctx).maybePop(),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      SelChip(s.t('list.filter.all'), selected: _filter == 'all', onTap: () => setState(() => _filter = 'all')),
                      for (final String c in cats)
                        SelChip(
                          L.categoryLabel(c, s.lang),
                          selected: _filter == c,
                          onTap: () => setState(() => _filter = c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final String c in shown) ...<Widget>[
                    _GroupCard(state: s, list: list, category: c),
                    const SizedBox(height: 12),
                  ],
                  PillButton(
                    label: s.t('list.add'),
                    primary: false,
                    height: 46,
                    fontSize: 15,
                    onTap: () => Navigator.of(ctx).push(
                      MaterialPageRoute<void>(builder: (_) => ItemFormScreen(state: s, listId: list.id)),
                    ),
                  ),
                ],
              ),
              const Sparkles(),
            ],
          ),
        );
      },
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.state, required this.list, required this.category});

  final AppState state;
  final PackingList list;
  final String category;

  @override
  Widget build(BuildContext context) {
    final List<Item> items = state.items.where((Item i) => i.category == category).toList(growable: false);
    if (items.isEmpty) return const SizedBox.shrink();
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => RegisterTagScreen(state: state)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Kicker('${L.categoryLabel(category, state.lang).toUpperCase()} · ${items.length}'),
          const SizedBox(height: 4),
          for (int i = 0; i < items.length; i++) ...<Widget>[
            if (i > 0) const Sep(),
            InkWell(
              onLongPress: () async {
                final bool ok = await confirmRemoveItem(context, state, items[i].name);
                if (ok) state.removeItem(items[i].name);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            items[i].name,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: BS.ink),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            state.t('pocket.${items[i].pocket}.place'),
                            style: const TextStyle(fontSize: 11, color: BS.ink2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    BSSwitch(
                      value: list.items.contains(items[i].name),
                      onChanged: (_) => state.toggleListItem(list.id, items[i].name),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
