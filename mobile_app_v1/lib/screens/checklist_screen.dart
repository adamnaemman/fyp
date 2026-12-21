import 'package:flutter/material.dart';

import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'add_item_sheet.dart';
import 'item_detail_screen.dart';
import 'missing_screen.dart';
import '../widgets/confirm_remove.dart';

/// Pushed screen after a scan (v5 screen "2 · Checklist").
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext ctx) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final List<Item> items = state.items;
        return BgScaffold(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: ScreenHeader(
                  title: state.t('checklist.title'),
                  subtitle: state.t('checklist.subtitle', args: <String, String>{'n': '${items.length}'}),
                  onBack: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Kicker(state.t('connect.statusTitle')),
                                const SizedBox(height: 4),
                                Text(
                                  state.t('connect.presentOf', args: <String, String>{
                                    'a': '${state.presentCount}',
                                    'b': '${state.totalCount}',
                                  }),
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: BS.ink),
                                ),
                              ],
                            ),
                          ),
                          if (state.missingItems.isNotEmpty)
                            PillTag(
                              state.t('connect.missingN', args: <String, String>{'n': '${state.missingItems.length}'}),
                              bg: const Color(0xFFF9D7CB),
                              fg: BS.alert,
                            )
                          else
                            PillTag(state.t('find.noMissing')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        state.t('checklist.removeHint'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 11.5, color: BS.ink2),
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final Item item in items)
                      Dismissible(
                        key: ValueKey<String>('item-${item.id}'),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) => confirmRemoveItem(context, state, item.name),
                        onDismissed: (_) => state.removeItem(item.name),
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9D7CB),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(state.t('remove.confirm'),
                                  style: const TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.w700, color: BS.alert)),
                              const SizedBox(width: 6),
                              const Icon(Icons.delete_outline_rounded, color: BS.alert, size: 22),
                            ],
                          ),
                        ),
                        child: _ItemRow(state: state, item: item),
                      ),
                    const SizedBox(height: 12),
                    PillButton(
                      label: state.t('checklist.add'),
                      onTap: () => AddItemSheet.show(context, state, listId: 'daily'),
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

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.state, required this.item});

  final AppState state;
  final Item item;

  @override
  Widget build(BuildContext context) {
    final bool ok = item.present;
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      radius: 20,
      onTap: () {
        if (ok) {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => ItemDetailScreen(state: state, itemName: item.name)),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => MissingScreen(state: state, itemName: item.name)),
          );
        }
      },
      child: Row(
        children: [
          RoundIcon(
            icon: ok ? Icons.check_rounded : Icons.close_rounded,
            bg: ok ? BS.greenTint : const Color(0xFFF9D7CB),
            fg: ok ? BS.olive : BS.alert,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: BS.ink)),
                const SizedBox(height: 1),
                Text(
                  ok ? state.t('pocket.${item.pocket}.place') : state.t('checklist.notDetected'),
                  style: const TextStyle(fontSize: 11.5, color: BS.ink2),
                ),
              ],
            ),
          ),
          if (!ok) PillTag(state.t('checklist.missingTag'), bg: const Color(0xFFF9D7CB), fg: BS.alert),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: BS.ink2, size: 20),
        ],
      ),
    );
  }
}
