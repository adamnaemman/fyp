import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'bluetooth_off_screen.dart';
import 'loading_screen.dart';
import 'searching_screen.dart';
import 'sync_wifi_screen.dart';

/// Tab 1 — Connect / status of the bag (v5 screens "1 · Connect" and
/// "4 · Connect (connected)").
class ConnectTab extends StatelessWidget {
  const ConnectTab({super.key, required this.state});

  final AppState state;

  void _scan(BuildContext context) {
    if (!state.isConnected) {
      if (state.btOff) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => BluetoothOffScreen(state: state)),
        );
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => SearchingScreen(state: state)),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LoadingScreen(state: state)),
    );
  }

  void _openDevice(BuildContext context, String name) {
    if (state.isConnected) return;
    if (state.btOff) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => BluetoothOffScreen(state: state)),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => SearchingScreen(state: state)),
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
    final bool connected = state.isConnected;
    final List<NearbyDevice> devices = connected
        ? state.nearbyDevices.where((NearbyDevice d) => d.paired || d.name == 'BagSense-68CC').take(1).toList()
        : state.nearbyDevices;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: <Widget>[
        const Wordmark(fontSize: 40),
        const SizedBox(height: 2),
        Text(state.t('connect.subtitle'), style: const TextStyle(fontSize: 14, color: BS.ink2)),
        const SizedBox(height: 18),
        GlassCard(
          padding: const EdgeInsets.all(20),
          onTap: connected
              ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => SyncWifiScreen(state: state)),
                  )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                connected ? state.t('connect.connected') : state.t('connect.notConnected'),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: BS.ink, height: 1.3),
              ),
              const SizedBox(height: 6),
              Text(
                connected ? state.t('connect.connectedHint') : state.t('connect.notConnectedHint'),
                style: const TextStyle(fontSize: 14, color: BS.ink2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        PillButton(
          label: state.t('connect.scanBtn'),
          busy: state.isSearching || state.inventoryBusy,
          onTap: (state.isSearching || state.inventoryBusy) ? null : () => _scan(context),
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
                    subtitle: connected ? null : _ago(devices[i]),
                    paired: connected,
                    onTap: connected ? null : () => _openDevice(context, devices[i].name),
                  ),
                ],
              ],
            ),
          ),
        if (devices.isNotEmpty) const SizedBox(height: 18),
        Center(
          child: Image.asset('assets/img/bag3d.png', height: 307, width: 264, fit: BoxFit.contain),
        ),
      ],
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.name, this.subtitle, this.paired = false, this.onTap});

  final String name;
  final String? subtitle;
  final bool paired;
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
          if (paired)
            Text(
              'paired',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: BS.olive),
            )
          else
            const Text('›', style: TextStyle(fontSize: 20, color: Color(0x733A1F0F))),
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: row);
  }
}
