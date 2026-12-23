import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/find_widgets.dart';
import '../widgets/nav_bar.dart';
import 'find_item_detail_screen.dart';

/// Find → Last location list: every item that has a GPS checkpoint or is
/// currently missing. Tap a row to open the shared item detail screen (which
/// links to the full Last location screen). Uses the shared item status.
class CheckpointsScreen extends StatelessWidget {
  const CheckpointsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final List<Item> rows = state.items
            .where((Item i) => state.lastSeenFor(i.name) != null || !i.present)
            .toList(growable: false);
        return BgScaffold(
          bottom: BottomNav(state: state, active: 2),
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: <Widget>[
                  ScreenHeader(
                    title: state.t('lastSeen.title'),
                    subtitle: state.t('checkpoints.sub'),
                    titleSize: 27,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 12),
                  if (state.findScanning) ...<Widget>[
                    FindNotice(title: state.t('find.scanning')),
                    const SizedBox(height: 12),
                  ] else if (!state.findHasScan) ...<Widget>[
                    FindNotice(title: state.t('find.neverScannedT'), body: state.t('find.neverScannedB')),
                    const SizedBox(height: 12),
                  ] else if (!state.isConnected) ...<Widget>[
                    FindNotice(title: state.t('find.notConnected'), body: state.t('find.notConnectedBody')),
                    const SizedBox(height: 12),
                  ],
                  if (rows.isEmpty)
                    Text(state.t('checkpoints.empty'), style: const TextStyle(fontSize: 13, color: BS.ink2))
                  else
                    GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Column(
                        children: <Widget>[
                          for (int i = 0; i < rows.length; i++) ...<Widget>[
                            if (i > 0) const Sep(margin: EdgeInsets.symmetric(horizontal: 18)),
                            _CheckpointRow(state: state, item: rows[i]),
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

class _CheckpointRow extends StatelessWidget {
  const _CheckpointRow({required this.state, required this.item});

  final AppState state;
  final Item item;

  @override
  Widget build(BuildContext context) {
    final LastSeenLocation? last = state.lastSeenFor(item.name);
    final DateTime? seenAt = item.lastSeen;
    final String seenLine = seenAt == null
        ? state.t('detail.neverSeen')
        : state.t('find.lastSeen', args: <String, String>{'time': L.clock(seenAt)});
    final String sub = last == null ? seenLine : '$seenLine · ± ${last.accuracyM} m';
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => FindItemDetailScreen(state: state, itemName: item.name)),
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
                  Text(sub, style: const TextStyle(fontSize: 11, color: BS.ink2), maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 8),
            item.present ? PillTag.ok(state.t('checklist.present')) : PillTag.alert(state.t('checklist.missing')),
            const Icon(Icons.chevron_right_rounded, color: BS.inkMuted),
          ],
        ),
      ),
    );
  }
}
