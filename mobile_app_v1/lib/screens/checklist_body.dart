import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'add_item_chooser.dart';
import 'foreign_tag_screen.dart';
import 'missing_screen.dart';
import 'item_detail_screen.dart';
import '../widgets/confirm_remove.dart';

/// The "2 · Checklist" section: bag status card + one card of checklist rows
/// (green dot present / red ✕ missing) + "+ ADD ITEM".
///
/// Reads only from [AppState] (which delegates to the repository). It is used
/// inline on the Beg tab (connection + checklist) and by the standalone
/// [ChecklistScreen] route (tour step 2). Rows follow the active packing list;
/// with no list they fall back to the whole catalogue.
class ChecklistSection extends StatelessWidget {
  const ChecklistSection({super.key, required this.state, this.showTitle = false});

  final AppState state;

  /// Standalone route shows the "Daily bag" header and its scan subtitle.
  final bool showTitle;

  void _open(BuildContext context, Item item) {
    if (item.present) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ItemDetailScreen(state: state, itemName: item.name)),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => MissingScreen(state: state, itemName: item.name)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final PackingList? active = state.activeList;
    final List<Item> items = active == null ? state.items : state.itemsOfList(active);
    final int present = items.where((Item i) => i.present).length;
    final DateTime? sync = state.lastSync;
    final String sub = state.t('checklist.scanSub', args: <String, String>{
      'time': sync == null ? L.clock(state.now) : L.clock(sync),
      'n': '${items.length}',
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showTitle) ...<Widget>[
          ScreenHeader(title: state.t('checklist.bagTitle'), subtitle: sub, titleSize: 27, subtitleSize: 14),
          const SizedBox(height: 12),
        ],
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  state.t('checklist.status'),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.4,
                    color: BS.ink2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  state.t('checklist.presentOf', args: <String, String>{'a': '$present', 'b': '${items.length}'}),
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: BS.ink),
                ),
              ),
            ],
          ),
        ),
        if (state.hasForeignTag) ...<Widget>[
          const SizedBox(height: 12),
          GlassCard(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
            color: const Color(0xE6FFEDE4),
            borderColor: const Color(0xA6F27267),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => ForeignTagScreen(state: state)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  state.t('foreign.bannerT'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: BS.ink),
                ),
                const SizedBox(height: 6),
                Text(
                  state.t('foreign.bannerBtn'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: BS.accent, letterSpacing: 0.4),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
          child: Column(
            children: <Widget>[
              for (int i = 0; i < items.length; i++) ...<Widget>[
                if (i > 0) const Sep(margin: EdgeInsets.symmetric(horizontal: 18)),
                _ChecklistRow(
                  item: items[i],
                  missingLabel: state.t('checklist.missing'),
                  onTap: () => _open(context, items[i]),
                  onLongPress: () async {
                    final bool ok = await confirmRemoveItem(context, state, items[i].name);
                    if (ok) state.removeItem(items[i].name);
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        PillButton(
          label: state.t('checklist.add'),
          primary: false,
          height: 48,
          fontSize: 15,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => AddItemChooser(state: state)),
            );
          },
        ),
      ],
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.item,
    required this.missingLabel,
    required this.onTap,
    this.onLongPress,
  });

  final Item item;
  final String missingLabel;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final bool ok = item.present;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 16,
              child: ok
                  ? const Center(child: Dot(color: BS.olive, size: 10))
                  : const Icon(Icons.close_rounded, size: 16, color: BS.alert),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                item.name,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: BS.ink),
              ),
            ),
            if (!ok)
              Text(
                missingLabel,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.alert),
              ),
          ],
        ),
      ),
    );
  }
}
