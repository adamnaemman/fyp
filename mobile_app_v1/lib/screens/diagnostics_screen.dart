import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Diagnostics sub-screen: BLE contract (UUIDs + MTU), app/firmware version,
/// last test line and the current connection/mode status. The Settings tab
/// keeps only a single entry that opens this screen.
class DiagnosticsScreen extends StatelessWidget {
  const DiagnosticsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final String versionLine = state.t('settings.versionLine', args: <String, String>{
          'v': kAppVersion,
          'date': L.dayMonthYear(DateTime(2026, 12, 4), state.lang),
        });
        final DateTime? sync = state.lastSync;
        return BgScaffold(
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: <Widget>[
                  ScreenHeader(
                    title: state.t('settings.diag'),
                    subtitle: state.t('diag.sub'),
                    titleSize: 27,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Kicker(state.t('settings.bleTitle')),
                        const SizedBox(height: 8),
                        Text(state.t('settings.bleService'), style: const TextStyle(fontSize: 12, color: BS.ink)),
                        Text(state.t('settings.bleEpc'), style: const TextStyle(fontSize: 12, color: BS.ink)),
                        Text(state.t('settings.bleControl'), style: const TextStyle(fontSize: 12, color: BS.ink)),
                        Text(state.t('settings.bleStatus'), style: const TextStyle(fontSize: 12, color: BS.ink)),
                        Text(state.t('settings.bleMtu'), style: const TextStyle(fontSize: 12, color: BS.ink2)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Kicker(state.t('settings.versionTitle')),
                        const SizedBox(height: 8),
                        Text(
                          versionLine,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: BS.ink),
                        ),
                        const SizedBox(height: 4),
                        Text(state.t('settings.testLine'), style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.4)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Kicker(state.t('diag.statusTitle')),
                        const SizedBox(height: 8),
                        InfoRow(
                          label: state.t('diag.mode'),
                          value: state.t(state.isSimulatorMode ? 'diag.simOn' : 'diag.simOff'),
                        ),
                        const Sep(),
                        InfoRow(
                          label: state.t('diag.connection'),
                          value: state.t(state.isConnected ? 'settings.connected' : 'settings.disconnected'),
                        ),
                        const Sep(),
                        InfoRow(
                          label: state.t('settings.lastSync'),
                          value: sync == null ? state.t('settings.never') : L.clock(sync),
                        ),
                        const Sep(),
                        InfoRow(label: state.t('diag.battery'), value: state.t('diag.batteryValue')),
                      ],
                    ),
                  ),
                ],
              ),
              const Sparkles(),
            ],
          ),
        );
      },
    );
  }
}
