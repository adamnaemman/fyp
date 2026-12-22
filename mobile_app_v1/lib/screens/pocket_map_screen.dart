import 'package:flutter/material.dart';

import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';
import 'last_seen_screen.dart';

/// v5 screen "2a · Peta poket": pockets A/B/C with their tags (in-bag view).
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
                  for (final String p in AppState.kPockets) ...<Widget>[
                    _PocketCard(state: state, pocket: p),
                    const SizedBox(height: 12),
                  ],
                  NoteCard(title: state.t('pocketMap.noteTitle'), body: state.t('pocketMap.noteBody')),
                  const SizedBox(height: 12),
                  PillButton(
                    label: state.t('pocketMap.cta'),
                    primary: false,
                    height: 48,
                    fontSize: 14,
                    onTap: () {
                      final String name = state.missingItems.isNotEmpty
                          ? state.missingItems.first.name
                          : (state.items.isNotEmpty ? state.items.first.name : '');
                      if (name.isEmpty) return;
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => LastSeenScreen(state: state, itemName: name)),
                      );
                    },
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

class _PocketCard extends StatelessWidget {
  const _PocketCard({required this.state, required this.pocket});

  final AppState state;
  final String pocket;

  @override
  Widget build(BuildContext context) {
    final List<Item> items = state.itemsInPocket(pocket);
    final int minute = state.pocketUpdateMinute(pocket);
    final String updated = '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';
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
          const SizedBox(height: 8),
          for (final Item it in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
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
                    child: Text(it.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: BS.ink)),
                  ),
                  Text(
                    it.present ? state.t('checklist.present') : state.t('checklist.missing'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: it.present ? BS.olive : BS.alert,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
