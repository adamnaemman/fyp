import 'package:flutter/material.dart';

import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'item_detail_screen.dart';
import 'last_seen_screen.dart';
import 'missing_screen.dart';

/// Tab 3 — Find in bag / pocket map / last-seen shortcut (v5 screens 2a, 2h,
/// 3 and 2f entry points).
class SearchTab extends StatelessWidget {
  const SearchTab({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final List<Item> signals = state.signalItems;
    final Item? strongest = signals.isEmpty ? null : signals.first;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        ScreenHeader(title: state.t('find.title'), subtitle: state.t('find.kicker')),
        const SizedBox(height: 12),
        if (state.hasMissing) ...[
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => MissingScreen(state: state, itemName: state.missingItems.first.name),
                ),
              );
            },
            child: AlertCard(
              title: state.t('connect.missingN', args: <String, String>{'n': '${state.missingItems.length}'}),
              body: '${state.missingItems.map((Item i) => i.name).join(', ')} · ${state.t('find.lastLoc')}',
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (strongest != null) ...[
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Kicker(state.t('find.signalCard')),
                const SizedBox(height: 4),
                Kicker(
                  state.t('find.strongest', args: <String, String>{'name': strongest.name.toUpperCase()}),
                  color: BS.ink2,
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(strongest.name,
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: BS.ink)),
                    ),
                    SignalBars(rssi: strongest.lastRssi ?? -90),
                    const SizedBox(width: 6),
                    Text('${strongest.lastRssi} dBm', style: const TextStyle(fontSize: 12, color: BS.ink2)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(state.t('find.hint'), style: const TextStyle(fontSize: 12.5, color: BS.ink2, height: 1.4)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                for (final Item it in signals)
                  InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => ItemDetailScreen(state: state, itemName: it.name)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(it.name,
                                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: BS.ink)),
                          ),
                          Text(state.t('pocket.${it.pocket}.place'),
                              style: const TextStyle(fontSize: 11.5, color: BS.ink2)),
                          const SizedBox(width: 10),
                          SignalBars(rssi: it.lastRssi ?? -90),
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 52,
                            child: Text('${it.lastRssi} dBm',
                                textAlign: TextAlign.right, style: const TextStyle(fontSize: 11.5, color: BS.ink2)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ] else ...[
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Text(state.t('find.noSignal'), style: const TextStyle(fontSize: 13, color: BS.ink2)),
          ),
        ],
        const SizedBox(height: 14),
        Kicker(state.t('find.pocketMap')),
        const SizedBox(height: 8),
        for (final String p in AppState.kPockets)
          GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(state.t('pocket.$p.place'),
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: BS.ink)),
                    ),
                    PillTag(
                      state.t('find.tagsInPocket', args: <String, String>{
                        'n': '${state.items.where((Item i) => i.pocket == p).length}',
                      }),
                      bg: BS.chip,
                      fg: BS.ink2,
                      bold: false,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final Item it in state.items.where((Item i) => i.pocket == p))
                      PillTag(
                        it.name,
                        bg: it.present ? BS.chip : const Color(0xFFF9D7CB),
                        fg: it.present ? BS.ink2 : BS.alert,
                        bold: false,
                      ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),
        Text(state.t('find.pocketsNote'), style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.4)),
        const SizedBox(height: 12),
        for (final MapEntry<String, LastSeenLocation> e in state.allLastSeen.entries)
          GlassCard(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => LastSeenScreen(state: state, itemName: e.key)),
              );
            },
            child: Row(
              children: [
                const RoundIcon(icon: Icons.location_on_rounded, bg: BS.chip, fg: BS.kicker, size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Kicker(state.t('find.lastLoc')),
                      const SizedBox(height: 2),
                      Text('${e.key} · ${e.value.label}',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: BS.ink)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: BS.ink2),
              ],
            ),
          ),
        const SizedBox(height: 10),
        PillButton(
          label: state.t('find.rescan'),
          primary: false,
          icon: Icons.refresh_rounded,
          busy: state.inventoryBusy,
          onTap: state.inventoryBusy || !state.isConnected
              ? null
              : () async {
                  await state.requestScan();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.t('connect.presentOf', args: <String, String>{
                        'a': '${state.presentCount}',
                        'b': '${state.totalCount}',
                      })),
                    ),
                  );
                },
        ),
        if (!state.isConnected) ...[
          const SizedBox(height: 8),
          Text(
            state.t('connect.notConnectedHint'),
            style: const TextStyle(fontSize: 12, color: BS.ink2),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
