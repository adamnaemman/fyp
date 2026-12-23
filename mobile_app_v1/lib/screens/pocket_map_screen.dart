import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/find_widgets.dart';
import '../widgets/nav_bar.dart';
import 'change_location_screen.dart';
import 'find_item_detail_screen.dart';

/// Find → Pocket map: which pocket an item is in (in-bag view, not GPS).
///
/// One job: tap a detected (present) item to move THAT item to another pocket.
/// A missing item has no pocket to move — tapping it opens its detail screen.
/// The "updated" time per pocket is the bag's latest scan (shared status).
class PocketMapScreen extends StatelessWidget {
  const PocketMapScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        return BgScaffold(
          bottom: BottomNav(state: state, active: 2),
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: <Widget>[
                  ScreenHeader(
                    title: state.t('pocketMap.title'),
                    subtitle: state.t('pocketMap.sub'),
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
                  for (final String p in AppState.kPockets) ...<Widget>[
                    _PocketCard(state: state, pocket: p),
                    const SizedBox(height: 12),
                  ],
                  NoteCard(title: state.t('pocketMap.noteTitle'), body: state.t('pocketMap.noteBody')),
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

class _PocketCard extends StatelessWidget {
  const _PocketCard({required this.state, required this.pocket});

  final AppState state;
  final String pocket;

  @override
  Widget build(BuildContext context) {
    final List<Item> items = state.itemsInPocket(pocket);
    final DateTime? scanAt = state.findLastScan;
    final String updated = scanAt == null ? '—' : L.clock(scanAt);
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              GlyphBadge(pocket, size: 36, bg: BS.peach, fg: BS.ink, fontSize: 15.12),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      state.t('pocket.$pocket.place'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.ink),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      state.t('pocketMap.updated', args: <String, String>{'n': '${items.length}', 'time': updated}),
                      style: const TextStyle(fontSize: 11, color: BS.kicker),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Sep(),
          const SizedBox(height: 4),
          for (final Item it in items)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                if (it.present) {
                  // Detected item: tap to move THIS item to another pocket.
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ChangeLocationScreen(state: state, itemName: it.name, popOnSave: true),
                    ),
                  );
                } else {
                  // Missing item: no move — open the shared item detail.
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => FindItemDetailScreen(state: state, itemName: it.name),
                    ),
                  );
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 18,
                      child: it.present
                          ? const Center(child: Dot(color: BS.olive, size: 9))
                          : const Icon(Icons.close_rounded, size: 14, color: BS.alert),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            it.name,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: BS.ink),
                          ),
                          if (!it.present && it.lastSeen != null) ...<Widget>[
                            const SizedBox(height: 1),
                            Text(
                              state.t('find.lastSeen', args: <String, String>{'time': L.clock(it.lastSeen!)}),
                              style: const TextStyle(fontSize: 10, color: BS.ink2),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Text(
                      it.present ? state.t('checklist.present') : state.t('checklist.missing'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: it.present ? BS.olive : BS.alert,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      it.present ? Icons.swap_horiz_rounded : Icons.chevron_right_rounded,
                      size: 16,
                      color: it.present ? BS.kicker : BS.inkMuted,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
