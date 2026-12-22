import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/confirm_remove.dart';
import '../widgets/nav_bar.dart';
import '../widgets/tour_overlay.dart';
import 'ai_review_screen.dart';
import 'item_detail_screen.dart';
import 'missing_screen.dart';

/// v5 screen "2 · Checklist" ("Beg harian"): scan result grouped in one card,
/// green dot = present, red ✕ = missing. Reached after a scan (screen 6).
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key, required this.state});

  final AppState state;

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

  Future<void> _tourNext(BuildContext context) async {
    final String name = state.missingItems.isNotEmpty ? state.missingItems.first.name : state.items.first.name;
    state.setTourStep(3);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => MissingScreen(state: state, itemName: name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final List<Item> items = state.items;
        final DateTime? sync = state.lastSync;
        final String sub = state.t('checklist.scanSub', args: <String, String>{
          'time': sync == null ? L.clock(state.now) : L.clock(sync),
          'n': '${items.length}',
        });
        return Stack(
          children: <Widget>[
            BgScaffold(
              bottom: BottomNav(state: state, active: 1),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) {
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: <Widget>[
                      ScreenHeader(title: state.t('checklist.bagTitle'), subtitle: sub, titleSize: 27, subtitleSize: 14),
                      const SizedBox(height: 12),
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
                            Text(
                              state.t('checklist.presentOf', args: <String, String>{
                                'a': '${state.presentCount}',
                                'b': '${state.totalCount}',
                              }),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: BS.ink),
                            ),
                          ],
                        ),
                      ),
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
                            MaterialPageRoute<void>(builder: (_) => AiReviewScreen(state: state)),
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
            if (state.tourStep == 2)
              TourOverlay(
                state: state,
                step: 2,
                onNext: () => _tourNext(context),
                onSkip: () => state.setTourStep(null),
              ),
          ],
        );
      },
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
