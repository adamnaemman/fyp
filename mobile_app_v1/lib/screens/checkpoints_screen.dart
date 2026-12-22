import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';
import 'last_seen_screen.dart';

/// "Last seen" list (Cari → Last seen): every item that has a GPS checkpoint
/// or is currently missing. Tap a row to open screen 2f for that item.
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
    final String sub;
    if (last != null) {
      final String hm = L.clock(last.time);
      sub = '${last.label} · $hm';
    } else if (state.locationUnavailable) {
      sub = state.t('lastSeen.unavailableT');
    } else {
      sub = state.t('lastSeen.noneYet');
    }
    return InkWell(
      onTap: last == null
          ? null
          : () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => LastSeenScreen(state: state, itemName: item.name)),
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
            if (last != null) const Icon(Icons.chevron_right_rounded, color: BS.inkMuted),
          ],
        ),
      ),
    );
  }
}
