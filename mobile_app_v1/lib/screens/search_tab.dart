import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/find_widgets.dart';
import 'find_item_detail_screen.dart';

/// Tab 3 — Find in bag: "is it detected and how strong".
///
/// Reads the same latest scan as the Bag tab (one shared item status):
/// detected items show their RSSI reading, missing items show no dBm. Tap a
/// row to open the shared item detail screen.
class SearchTab extends StatelessWidget {
  const SearchTab({super.key, required this.state});

  final AppState state;

  Future<void> _scanAgain(BuildContext context) async {
    final bool ok = await state.requestFindScan();
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.t('find.scanNeedsBag'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final List<Item> detected = state.detectedItems;
        final Item? strongest = detected.isEmpty ? null : detected.first;
        final Set<String> detectedNames = detected.map((Item i) => i.name).toSet();
        final List<Item> rest = state.items.where((Item i) => !detectedNames.contains(i.name)).toList(growable: false);
        final List<Item> allItems = <Item>[...detected, ...rest];
        return Stack(
          children: <Widget>[
            ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: <Widget>[
                ScreenHeader(
                  title: state.t('find.title'),
                  subtitle: state.t('find.sub', args: <String, String>{'name': strongest?.name ?? '—'}),
                  titleSize: 27,
                ),
                const SizedBox(height: 12),
                if (state.findScanning) ...<Widget>[
                  FindNotice(title: state.t('find.scanning')),
                  const SizedBox(height: 12),
                ] else if (!state.findHasScan) ...<Widget>[
                  FindNotice(title: state.t('find.neverScannedT'), body: state.t('find.neverScannedB')),
                  const SizedBox(height: 12),
                ] else ...<Widget>[
                  if (!state.isConnected) ...<Widget>[
                    FindNotice(title: state.t('find.notConnected'), body: state.t('find.notConnectedBody')),
                    const SizedBox(height: 12),
                  ],
                  if (strongest != null) ...<Widget>[
                    GlassCard(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Kicker(state.t(
                            'find.strongestKicker',
                            args: <String, String>{'name': strongest.name.toUpperCase()},
                          )),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '${strongest.lastRssi} dBm',
                                    style: const TextStyle(
                                      fontFamily: 'SonsieOne',
                                      fontSize: 32,
                                      color: BS.ink,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      state.t(
                                        SignalBars.levelFor(strongest.lastRssi) >= 3
                                            ? 'find.near'
                                            : SignalBars.levelKey(strongest.lastRssi),
                                      ),
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: BS.olive,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      state.t('find.strong'),
                                      style: const TextStyle(fontSize: 11, color: BS.kicker),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SignalBars(rssi: strongest.lastRssi, barWidth: 26, gap: 6),
                          const SizedBox(height: 8),
                          Text(
                            state.t('find.rssiNote'),
                            style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    GlassCard(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Kicker(state.t('find.allTags', args: <String, String>{'n': '${allItems.length}'})),
                          const SizedBox(height: 4),
                          for (int i = 0; i < allItems.length; i++) ...<Widget>[
                            if (i > 0) const Sep(),
                            InkWell(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => FindItemDetailScreen(state: state, itemName: allItems[i].name),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            allItems[i].name,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: BS.ink,
                                            ),
                                          ),
                                          if (!allItems[i].present && allItems[i].lastSeen != null) ...<Widget>[
                                            const SizedBox(height: 1),
                                            Text(
                                              state.t('find.lastSeen', args: <String, String>{
                                                'time': L.clock(allItems[i].lastSeen!),
                                              }),
                                              style: const TextStyle(fontSize: 10, color: BS.ink2),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Text(
                                      state.findRssi(allItems[i]) == null ? '—' : '${allItems[i].lastRssi} dBm',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: BS.ink2,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    findLevelPill(state, allItems[i]),
                                    const SizedBox(width: 2),
                                    const Icon(Icons.chevron_right_rounded, size: 18, color: BS.inkMuted),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ] else ...<Widget>[
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Text(state.t('find.nothingDetected'), style: const TextStyle(fontSize: 13, color: BS.ink2)),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
                NoteCard(title: state.t('find.howTitle'), body: state.t('find.howBody')),
                const SizedBox(height: 12),
                PillButton(
                  label: state.t('find.rescan'),
                  busy: state.inventoryBusy,
                  onTap: state.inventoryBusy ? null : () => _scanAgain(context),
                ),
                const SizedBox(height: 12),
              ],
            ),
            const Sparkles(),
          ],
        );
      },
    );
  }
}
