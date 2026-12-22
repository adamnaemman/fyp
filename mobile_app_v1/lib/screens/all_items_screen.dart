import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';
import 'item_detail_screen.dart';

/// "All items" screen: every catalogue item with a search box (name, category,
/// EPC). Tap a row for the item detail (edit + delete with confirmation).
class AllItemsScreen extends StatefulWidget {
  const AllItemsScreen({super.key, required this.state});

  final AppState state;

  @override
  State<AllItemsScreen> createState() => _AllItemsScreenState();
}

class _AllItemsScreenState extends State<AllItemsScreen> {
  final TextEditingController _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  List<Item> _filter(List<Item> all) {
    final String q = _q.text.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where((Item i) =>
            i.name.toLowerCase().contains(q) ||
            L.categoryLabel(i.category, widget.state.lang).toLowerCase().contains(q) ||
            i.category.toLowerCase().contains(q) ||
            i.epc.toLowerCase().contains(q))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    return ListenableBuilder(
      listenable: s,
      builder: (BuildContext context, _) {
        final List<Item> all = s.items;
        final List<Item> rows = _filter(all);
        return BgScaffold(
          bottom: BottomNav(state: s, active: 1),
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: <Widget>[
                  ScreenHeader(
                    title: s.t('allItems.title'),
                    subtitle: s.t('allItems.sub', args: <String, String>{'n': '${all.length}'}),
                    titleSize: 27,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                    child: BsField(
                      controller: _q,
                      hint: s.t('allItems.hint'),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (rows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(s.t('allItems.empty'), style: const TextStyle(fontSize: 13, color: BS.ink2)),
                    )
                  else
                    GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Column(
                        children: <Widget>[
                          for (int i = 0; i < rows.length; i++) ...<Widget>[
                            if (i > 0) const Sep(margin: EdgeInsets.symmetric(horizontal: 18)),
                            _ItemRow(state: s, item: rows[i]),
                          ],
                        ],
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

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.state, required this.item});

  final AppState state;
  final Item item;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ItemDetailScreen(state: state, itemName: item.name)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: <Widget>[
            Dot(color: item.present ? BS.olive : BS.alert, size: 9),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(item.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.ink)),
                  const SizedBox(height: 2),
                  Text(
                    '${L.categoryLabel(item.category, state.lang)} · ${state.t('pocket.${item.pocket}.place')}',
                    style: const TextStyle(fontSize: 11, color: BS.ink2),
                  ),
                ],
              ),
            ),
            if (!item.present) PillTag.alert(state.t('checklist.missing')),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: BS.inkMuted),
          ],
        ),
      ),
    );
  }
}
