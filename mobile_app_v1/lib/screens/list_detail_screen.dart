import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'add_item_sheet.dart';
import '../widgets/confirm_remove.dart';

/// v5 screen "5b · Butiran senarai": items grouped by category with switches.
class ListDetailScreen extends StatelessWidget {
  const ListDetailScreen({super.key, required this.state, required this.listId});

  final AppState state;
  final String listId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext ctx, _) {
        final PackingList? list = state.listById(listId);
        if (list == null) {
          return const BgScaffold(child: SizedBox.shrink());
        }
        final Map<String, List<Item>> byCat = <String, List<Item>>{};
        for (final Item it in state.items) {
          byCat.putIfAbsent(it.category, () => <Item>[]).add(it);
        }
        final List<String> cats = AppState.kCategories.where((String c) => byCat.containsKey(c)).toList();
        return BgScaffold(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: ScreenHeader(
                  title: state.listTitle(list),
                  subtitle: state.t('lists.itemsN', args: <String, String>{'n': '${list.items.length}'}),
                  onBack: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    for (final String c in cats) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 6),
                        child: Kicker(L.categoryLabel(c, state.lang).toUpperCase()),
                      ),
                      GlassCard(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: Column(
                          children: [
                            for (final Item it in byCat[c]!)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onLongPress: () async {
                                    final bool ok = await confirmRemoveItem(context, state, it.name);
                                    if (ok) state.removeItem(it.name);
                                  },
                                  child: Row(
                                    children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(it.name,
                                              style: const TextStyle(
                                                  fontSize: 14, fontWeight: FontWeight.w600, color: BS.ink)),
                                          Text(
                                            it.present
                                                ? state.t('pocket.${it.pocket}.place')
                                                : state.t('checklist.notDetected'),
                                            style: const TextStyle(fontSize: 11.5, color: BS.ink2),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Switch(
                                      value: list.items.contains(it.name),
                                      activeTrackColor: const Color(0xFFF2A28F),
                                      activeThumbColor: BS.coral,
                                      onChanged: (_) => state.toggleListItem(list.id, it.name),
                                    ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 4),
                    PillButton(
                      label: state.t('list.add'),
                      onTap: () => AddItemSheet.show(context, state, listId: list.id),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
