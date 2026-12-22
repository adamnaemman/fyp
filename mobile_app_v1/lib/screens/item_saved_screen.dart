import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';
import 'ai_review_screen.dart';
import 'checklist_screen.dart';

/// v5 screen "5h · Barang disimpan": success state with item summary.
class ItemSavedScreen extends StatelessWidget {
  const ItemSavedScreen({super.key, required this.state, required this.itemName});

  final AppState state;
  final String itemName;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext ctx, _) {
        final Item? item = state.itemByName(itemName);
        final String cat = item == null ? 'Lain-lain' : item.category;
        final String pocket = item?.pocket ?? 'A';
        final String epc = item?.epc ?? '—';
        final String catLabel = L.categoryLabel(cat, state.lang);
        return Stack(
          children: <Widget>[
            BgScaffold(
              bottom: BottomNav(state: state, active: 1),
              child: Stack(
                children: <Widget>[
                  ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: <Widget>[
                      ScreenHeader(
                        title: state.t('savedItem.title'),
                        subtitle: state.t('savedItem.sub', args: <String, String>{'name': itemName, 'category': catLabel}),
                      ),
                      const SizedBox(height: 12),
                      const Center(child: CheckBubble(size: 56)),
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          itemName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontFamily: 'SonsieOne', fontSize: 30, color: BS.ink, height: 1.2),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Center(
                        child: Text(
                          state.t('savedItem.line', args: <String, String>{
                            'category': catLabel,
                            'pocket': state.t('pocket.$pocket.short'),
                            'short': L.epcShort(epc),
                          }),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, color: BS.ink2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GlassCard(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Kicker(state.t('savedItem.summary')),
                            const SizedBox(height: 4),
                            InfoRow(label: state.t('savedItem.name'), value: itemName),
                            const Sep(),
                            InfoRow(label: state.t('savedItem.category'), value: catLabel),
                            const Sep(),
                            InfoRow(label: state.t('savedItem.pocket'), value: state.t('pocket.$pocket.short')),
                            const Sep(),
                            InfoRow(label: state.t('savedItem.tag'), value: L.epcShort(epc)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      NoteCard(title: state.t('savedItem.next'), body: state.t('savedItem.nextBody')),
                      const SizedBox(height: 16),
                      PillButton(
                        label: state.t('savedItem.done'),
                        onTap: () => Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute<void>(builder: (_) => ChecklistScreen(state: state)),
                          (Route<dynamic> r) => r.isFirst,
                        ),
                      ),
                      const SizedBox(height: 12),
                      PillButton(
                        label: state.t('savedItem.again'),
                        primary: false,
                        onTap: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(builder: (_) => AiReviewScreen(state: state)),
                        ),
                      ),
                    ],
                  ),
                  const Sparkles(),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
