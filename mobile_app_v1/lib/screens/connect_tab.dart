import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import 'checklist_screen.dart';

/// Tab 1 — Connect / status of the bag (v5 screen "1 · Connect" + "4 · Connect
/// (connected)").
class ConnectTab extends StatelessWidget {
  const ConnectTab({super.key, required this.state});

  final AppState state;

  Future<void> _scan(BuildContext context) async {
    final NavigatorState nav = Navigator.of(context);
    if (!state.isConnected) {
      await state.connectBag();
      return;
    }
    await state.requestScan();
    if (!context.mounted) return;
    nav.push(MaterialPageRoute<void>(builder: (_) => ChecklistScreen(state: state)));
  }

  Future<void> _openDevice(BuildContext context, String device) async {
    final NavigatorState nav = Navigator.of(context);
    if (!state.isConnected) {
      await state.connectBag();
    }
    if (!state.isConnected) return;
    await state.requestScan();
    if (!context.mounted) return;
    nav.push(MaterialPageRoute<void>(builder: (_) => ChecklistScreen(state: state)));
  }

  @override
  Widget build(BuildContext context) {
    final bool busy = state.isSearching || state.inventoryBusy;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        const Wordmark(fontSize: 34),
        const SizedBox(height: 2),
        Text(state.t('tagline'), style: const TextStyle(fontSize: 13, color: BS.ink2)),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Kicker(state.t('kicker.smartbag')),
                    const SizedBox(height: 6),
                    Text(
                      state.isConnected ? state.t('connect.connected') : state.t('connect.notConnected'),
                      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: BS.ink, height: 1.2),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      state.isConnected ? state.t('connect.connectedHint') : state.t('connect.notConnectedHint'),
                      style: const TextStyle(fontSize: 12.5, color: BS.ink2, height: 1.35),
                    ),
                    if (state.isConnected && state.hasRound) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          PillTag(state.t('connect.presentOf', args: <String, String>{
                            'a': '${state.presentCount}',
                            'b': '${state.totalCount}',
                          })),
                          if (state.missingItems.isNotEmpty)
                            PillTag(
                              state.t('connect.missingN', args: <String, String>{'n': '${state.missingItems.length}'}),
                              bg: const Color(0xFFF9D7CB),
                              fg: BS.alert,
                            ),
                        ],
                      ),
                    ],
                    if (state.lastSync != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${state.t('connect.lastSync')} ${state.timeLabel(state.lastSync!)}',
                        style: const TextStyle(fontSize: 11.5, color: BS.ink2),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Image.asset('assets/img/bag3d.png', height: 128, fit: BoxFit.contain),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PillButton(
          label: state.isSearching
              ? state.t('connect.searching')
              : state.inventoryBusy
                  ? state.t('connect.scanning')
                  : state.t('connect.scanBtn'),
          busy: busy,
          onTap: busy ? null : () => _scan(context),
        ),
        if (state.isSearching) ...[
          const SizedBox(height: 12),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: BS.coral),
                ),
                const SizedBox(width: 12),
                Text(state.t('connect.searching'), style: const TextStyle(fontSize: 13, color: BS.ink2)),
              ],
            ),
          ),
        ],
        if (state.devices.isNotEmpty) ...[
          const SizedBox(height: 16),
          Kicker(state.t('connect.devices')),
          const SizedBox(height: 8),
          for (final String d in state.devices)
            GlassCard(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: () => _openDevice(context, d),
              child: Row(
                children: [
                  const RoundIcon(icon: Icons.bluetooth_rounded, bg: BS.chip, fg: BS.kicker),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: BS.ink)),
                        Text(
                          state.isConnected ? state.t('connect.paired') : state.t('connect.tapToPair'),
                          style: const TextStyle(fontSize: 11.5, color: BS.ink2),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    state.isConnected ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
                    color: state.isConnected ? BS.olive : BS.ink2,
                    size: 20,
                  ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 18),
        GlassCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RoundIcon(icon: Icons.location_on_rounded, bg: BS.chip, fg: BS.kicker, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  state.t('lastSeen.note'),
                  style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
