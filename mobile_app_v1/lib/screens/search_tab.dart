import 'package:flutter/material.dart';

import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'pocket_map_screen.dart';

/// Tab 3 — Find in bag (v5 screen "2h · Cari dalam beg"): strongest signal,
/// RSSI bars, every tag list, usage note and rescan button.
class SearchTab extends StatelessWidget {
  const SearchTab({super.key, required this.state});

  final AppState state;

  Future<void> _rescan(BuildContext context) async {
    if (state.isConnected) {
      await state.requestScan();
    }
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PocketMapScreen(state: state)),
    );
  }

  PillTag _levelPill(int? rssi) {
    final int level = SignalBars.levelFor(rssi);
    final String label = state.t(SignalBars.levelKey(rssi));
    switch (level) {
      case 4:
      case 3:
        return PillTag.ok(label);
      case 2:
        return PillTag.warn(label);
      case 1:
        return PillTag.alert(label);
      default:
        return PillTag.grey(label);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Item> signals = state.signalItems;
    final Item? strongest = signals.isEmpty ? null : signals.first;
    final List<Item> allItems = <Item>[...signals, ...state.items.where((Item i) => i.lastRssi == null)];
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
            if (strongest != null) ...<Widget>[
              GlassCard(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Kicker(state.t('find.strongestKicker', args: <String, String>{'name': strongest.name.toUpperCase()})),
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
                              style: const TextStyle(fontFamily: 'SonsieOne', fontSize: 32, color: BS.ink, height: 1.2),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                state.t(SignalBars.levelFor(strongest.lastRssi) >= 3 ? 'find.near' : SignalBars.levelKey(strongest.lastRssi)),
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.olive),
                              ),
                              const SizedBox(height: 1),
                              Text(state.t('find.strong'), style: const TextStyle(fontSize: 11, color: BS.kicker)),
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
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                allItems[i].name,
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: BS.ink),
                              ),
                            ),
                            Text(
                              allItems[i].lastRssi == null ? '—' : '${allItems[i].lastRssi} dBm',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: BS.ink2),
                            ),
                            const SizedBox(width: 10),
                            _levelPill(allItems[i].lastRssi),
                          ],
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
                child: Text(state.t('find.noSignal'), style: const TextStyle(fontSize: 13, color: BS.ink2)),
              ),
              const SizedBox(height: 12),
            ],
            NoteCard(title: state.t('find.howTitle'), body: state.t('find.howBody')),
            const SizedBox(height: 12),
            PillButton(
              label: state.t('find.rescan'),
              busy: state.inventoryBusy,
              onTap: state.inventoryBusy ? null : () => _rescan(context),
            ),
            const SizedBox(height: 12),
          ],
        ),
        const Sparkles(),
      ],
    );
  }
}
