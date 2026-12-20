import 'package:flutter/material.dart';

import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'last_seen_screen.dart';

/// v5 screen "3 · Missing item": alert, last tag read and shortcut to GPS.
class MissingScreen extends StatelessWidget {
  const MissingScreen({super.key, required this.state, required this.itemName});

  final AppState state;
  final String itemName;

  Future<void> _scanAgain(BuildContext context) async {
    final NavigatorState nav = Navigator.of(context);
    await state.requestScan();
    final Item? it = state.itemByName(itemName);
    if (it != null && it.present) {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext ctx, _) {
        final Item? item = state.itemByName(itemName);
        if (item == null) {
          return const BgScaffold(child: SizedBox.shrink());
        }
        final LastSeenLocation? last = state.lastSeenFor(itemName);
        final DateTime now = state.now;
        return BgScaffold(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: ScreenHeader(
                  title: state.t('missing.title'),
                  subtitle: state.t('missing.kicker'),
                  onBack: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    AlertCard(
                      title: state.t('missing.alertTitle', args: <String, String>{'n': '15'}),
                      body: state.t('missing.alertBody', args: <String, String>{
                        'name': item.name,
                        'pocket': state.t('pocket.${item.pocket}.place'),
                        'time': state.timeLabel(_fallbackTime(item, now)),
                      }),
                    ),
                    const SizedBox(height: 12),
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Kicker(state.t('item.details')),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const RoundIcon(icon: Icons.tag_rounded, bg: BS.chip, fg: BS.kicker, size: 40),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.name,
                                        style: const TextStyle(
                                            fontSize: 18, fontWeight: FontWeight.w600, color: BS.ink)),
                                    Text(item.epc, style: const TextStyle(fontSize: 11.5, color: BS.ink2)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.bluetooth_searching_rounded, size: 16, color: BS.ink2),
                              const SizedBox(width: 6),
                              Text(
                                item.lastRssi != null
                                    ? 'RSSI ${item.lastRssi} dBm'
                                    : state.t('item.neverRead'),
                                style: const TextStyle(fontSize: 12, color: BS.ink2),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (last != null) ...[
                      const SizedBox(height: 12),
                      GlassCard(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => LastSeenScreen(state: state, itemName: item.name),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            const RoundIcon(icon: Icons.location_on_rounded, bg: BS.chip, fg: BS.kicker, size: 40),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Kicker(state.t('missing.lastSeen')),
                                  const SizedBox(height: 3),
                                  Text(
                                    state.t('lastSeen.lastSeenAt', args: <String, String>{
                                      'name': item.name,
                                      'time': state.timeLabel(last.time),
                                    }),
                                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: BS.ink),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(last.label, style: const TextStyle(fontSize: 12, color: BS.ink2)),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, color: BS.ink2),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    if (last != null) ...[
                      PillButton(
                        label: state.t('missing.openLastSeen'),
                        primary: false,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => LastSeenScreen(state: state, itemName: item.name),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                    PillButton(
                      label: state.t('missing.scanAgain'),
                      busy: state.inventoryBusy,
                      onTap: state.inventoryBusy ? null : () => _scanAgain(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  DateTime _fallbackTime(Item item, DateTime now) {
    final DateTime? seen = item.lastSeen;
    if (seen != null) return seen;
    return DateTime(now.year, now.month, now.day, 9, 41);
  }
}
