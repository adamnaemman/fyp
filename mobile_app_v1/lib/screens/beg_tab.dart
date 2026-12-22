import 'package:flutter/material.dart';

import '../services/permission_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/permission_gate.dart';
import 'assistant_screen.dart';
import 'bluetooth_off_screen.dart';
import 'checklist_body.dart';
import 'loading_screen.dart';
import 'searching_screen.dart';

/// Tab 1 — "Beg": connection state + checklist (Phase 2).
///
/// * Not connected: bag status card, "SCAN FOR BAGSENSE" (discover + connect),
///   remembered devices.
/// * Connected: bag name, SCAN NOW, DISCONNECT, the packing-list switcher and
///   the checklist of the active list (green dot present / red ✕ missing).
class BegTab extends StatelessWidget {
  const BegTab({super.key, required this.state});

  final AppState state;

  Future<void> _connect(BuildContext context, {String? deviceId}) async {
    await state.refreshBluetoothAdapter();
    if (!context.mounted) return;
    if (state.btOff) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => BluetoothOffScreen(state: state)),
      );
      return;
    }
    if (state.requiresNearby && !state.nearbyGranted) {
      final bool ok = await ensurePermission(context, state, AppPerm.nearby);
      if (!ok || !context.mounted) return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => SearchingScreen(state: state, deviceId: deviceId)),
    );
  }

  void _scanNow(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LoadingScreen(state: state)),
    );
  }

  String _ago(NearbyDevice d) {
    final int mins = state.now.difference(d.lastSeen).inMinutes;
    final int m = mins < 1 ? 1 : mins;
    return state.t('dev.lastAgo', args: <String, String>{
      't': state.t('dev.minAgo', args: <String, String>{'n': '$m'}),
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final bool connected = state.isConnected;
        final List<NearbyDevice> devices = state.nearbyDevices;
        final PackingList? active = state.activeList;
        return ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: <Widget>[
            const Wordmark(fontSize: 40),
            const SizedBox(height: 2),
            Text(state.t('connect.subtitle'), style: const TextStyle(fontSize: 14, color: BS.ink2)),
            const SizedBox(height: 10),
            PillButton(
              label: state.t('assistant.open'),
              primary: false,
              height: 44,
              fontSize: 12,
              icon: Icons.chat_bubble_outline_rounded,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => AssistantScreen(state: state)),
              ),
            ),
            const SizedBox(height: 14),
            if (!connected) ...<Widget>[
              GlassCard(
                padding: const EdgeInsets.all(20),
                onTap: () => _connect(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      state.t('connect.notConnected'),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: BS.ink, height: 1.3),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      state.t('connect.notConnectedHint'),
                      style: const TextStyle(fontSize: 14, color: BS.ink2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              PillButton(
                label: state.t('connect.scanBtn'),
                busy: state.isSearching || state.inventoryBusy,
                onTap: (state.isSearching || state.inventoryBusy) ? null : () => _connect(context),
              ),
              const SizedBox(height: 18),
              if (devices.isNotEmpty)
                GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: <Widget>[
                      for (int i = 0; i < devices.length; i++) ...<Widget>[
                        if (i > 0) const Sep(margin: EdgeInsets.symmetric(horizontal: 20)),
                        _DeviceRow(
                          name: devices[i].name,
                          subtitle: _ago(devices[i]),
                          onTap: () => _connect(context, deviceId: devices[i].name),
                        ),
                      ],
                    ],
                  ),
                ),
              if (devices.isNotEmpty) const SizedBox(height: 18),
              Center(
                child: Image.asset('assets/img/bag3d.png', height: 307, width: 264, fit: BoxFit.contain),
              ),
            ] else ...<Widget>[
              // Connected state: bag name, Scan now, Disconnect, list switcher.
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const Dot(color: BS.olive, size: 10),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            state.connectedDeviceName,
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: BS.ink),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      state.t('connect.connected'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.greenInk),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.t('connect.connectedHint'),
                      style: const TextStyle(fontSize: 13, color: BS.ink2),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.t('beg.battery', args: <String, String>{'p': '78'}),
                      style: const TextStyle(fontSize: 11, color: BS.ink2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: PillButton(
                      label: state.t('beg.scanNow'),
                      busy: state.inventoryBusy,
                      onTap: state.inventoryBusy ? null : () => _scanNow(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PillButton(
                      label: state.t('beg.disconnect'),
                      primary: false,
                      onTap: () => state.disconnectBag(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (state.lists.isNotEmpty) ...<Widget>[
                Kicker(state.t('beg.listKicker')),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final PackingList l in state.lists)
                      SelChip(
                        state.listShortTitle(l),
                        selected: l.id == active?.id,
                        onTap: () => state.setActiveList(l.id),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
              ],
              ChecklistSection(state: state),
            ],
          ],
        );
      },
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.name, this.subtitle, this.onTap});

  final String name;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: <Widget>[
          const Dot(color: BS.olive, size: 9),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.ink)),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: const TextStyle(fontSize: 12, color: BS.ink2)),
                ],
              ],
            ),
          ),
          const Text('›', style: TextStyle(fontSize: 20, color: Color(0x733A1F0F))),
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: row);
  }
}
