import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';

/// v5 screen "6a · Sync Wi-Fi": bag Wi-Fi network, password, pending log.
class SyncWifiScreen extends StatefulWidget {
  const SyncWifiScreen({super.key, required this.state});

  final AppState state;

  @override
  State<SyncWifiScreen> createState() => _SyncWifiScreenState();
}

class _SyncWifiScreenState extends State<SyncWifiScreen> {
  final TextEditingController _pass = TextEditingController();

  @override
  void dispose() {
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    return BgScaffold(
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: <Widget>[
              ScreenHeader(
                title: s.t('wifi.title'),
                subtitle: s.t('wifi.sub'),
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Kicker(s.t('wifi.netKicker')),
                    const SizedBox(height: 8),
                    _NetRow(
                      name: s.t('wifi.net1'),
                      subtitle: s.t('wifi.net1.sub'),
                      selected: s.wifiNetwork == 'KICT-Guest',
                      onTap: () => s.setWifiNetwork('KICT-Guest'),
                    ),
                    const Sep(margin: EdgeInsets.symmetric(vertical: 4)),
                    _NetRow(
                      name: s.t('wifi.net2'),
                      subtitle: s.t('wifi.net2.sub'),
                      selected: s.wifiNetwork == 'Hotspot Adam',
                      onTap: () => s.setWifiNetwork('Hotspot Adam'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Kicker(s.t('wifi.pass')),
                    const SizedBox(height: 6),
                    BsField(controller: _pass, hint: '••••••••', obscure: true),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  children: <Widget>[
                    InfoRow(label: s.t('wifi.pending'), value: '12'),
                    const Sep(),
                    InfoRow(label: s.t('wifi.lastSync'), value: s.t('wifi.yesterday', args: <String, String>{'time': '18:30'})),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              PillButton(
                label: s.t('wifi.connect'),
                onTap: () => goTab(context, 3),
              ),
              const SizedBox(height: 10),
              Text(
                s.t('wifi.note'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.5),
              ),
            ],
          ),
          const Sparkles(),
        ],
      ),
    );
  }
}

class _NetRow extends StatelessWidget {
  const _NetRow({required this.name, required this.subtitle, required this.selected, required this.onTap});

  final String name;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: <Widget>[
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? BS.coral : Colors.transparent,
                shape: BoxShape.circle,
                border: selected ? null : Border.all(color: const Color(0x99E8502F), width: 1.2),
              ),
              child: selected
                  ? const Icon(Icons.check_rounded, size: 14, color: BS.textOnPrimary)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.ink)),
                  const SizedBox(height: 1),
                  Text(subtitle, style: const TextStyle(fontSize: 11, color: BS.kicker)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
