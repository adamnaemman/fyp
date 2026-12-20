import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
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
          decoration: const InputDecoration(hintText: 'cth. Balik kampung'),
          onSubmitted: (String v) => Navigator.pop(ctx, v),
        ),
        actions: [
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
    if (name != null && name.trim().isNotEmpty) {
      state.addList(name);
    }
    ctl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        ScreenHeader(title: state.t('lists.title'), subtitle: state.t('lists.kicker')),
        const SizedBox(height: 14),
        for (final PackingList l in state.lists)
          GlassCard(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => ListDetailScreen(state: state, listId: l.id)),
              );
            },
            child: Row(
              children: [
                RoundIcon(
                  icon: Icons.checklist_rounded,
                  bg: l.active ? const Color(0xFFFBE3D5) : BS.chip,
                  fg: l.active ? BS.accent : BS.ink2,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              state.listTitle(l),
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w600, color: BS.ink),
                            ),
                          ),
                          if (l.active) ...[
                            const SizedBox(width: 8),
                            PillTag(state.t('lists.active')),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${state.t('lists.itemsN', args: <String, String>{'n': '${l.items.length}'})}'
                        '${l.lastUsed != null ? ' · ${state.timeLabel(l.lastUsed!)}' : ''}',
                        style: const TextStyle(fontSize: 11.5, color: BS.ink2),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: BS.ink2),
              ],
            ),
          ),
        const SizedBox(height: 6),
        PillButton(
          label: state.t('lists.new'),
          primary: false,
          height: 46,
          onTap: () => _newList(context),
        ),
      ],
    );
  }
}
