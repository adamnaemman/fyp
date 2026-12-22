import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// v5 screen "0a · Izin akses": explains the two permissions before the
/// Android dialog. BT card shows AKTIF / PERLU (tap toggles the demo BT state so
/// the "Bluetooth mati" screen 0d can be reached without hardware).
class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key, required this.state, required this.onNext});

  final AppState state;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final bool btOn = !state.btOff;
        return BgScaffold(
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                children: <Widget>[
                  ScreenHeader(title: state.t('perm.title'), subtitle: state.t('perm.sub')),
                  const SizedBox(height: 12),
                  _PermCard(
                    badge: 'BT',
                    badgeBg: btOn ? BS.coralSoft : BS.peach,
                    badgeFg: btOn ? BS.textOnPrimary : BS.ink,
                    title: state.t('perm.bt'),
                    subtitle: state.t('perm.bt.sub'),
                    pill: btOn ? PillTag.ok(state.t('perm.active')) : PillTag.alert(state.t('perm.needed')),
                    onTap: () => state.setBtOff(!state.btOff),
                  ),
                  const SizedBox(height: 12),
                  _PermCard(
                    badge: 'GPS',
                    badgeBg: BS.peach,
                    badgeFg: BS.ink,
                    title: state.t('perm.gps'),
                    subtitle: state.t('perm.gps.sub'),
                    pill: state.gpsGranted
                        ? PillTag.ok(state.t('perm.active'))
                        : PillTag.alert(state.t('perm.needed')),
                  ),
                  const SizedBox(height: 12),
                  NoteCard(title: state.t('perm.why'), body: state.t('perm.why.body')),
                  const SizedBox(height: 16),
                  PillButton(
                    label: state.t('perm.allowAll'),
                    onTap: () {
                      state.setBtOff(false);
                      onNext();
                    },
                  ),
                  const SizedBox(height: 12),
                  PillButton(
                    label: state.t('perm.notNow'),
                    primary: false,
                    onTap: onNext,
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

class _PermCard extends StatelessWidget {
  const _PermCard({
    required this.badge,
    required this.badgeBg,
    required this.badgeFg,
    required this.title,
    required this.subtitle,
    required this.pill,
    this.onTap,
  });

  final String badge;
  final Color badgeBg;
  final Color badgeFg;
  final String title;
  final String subtitle;
  final Widget pill;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          GlyphBadge(badge, size: 42, bg: badgeBg, fg: badgeFg),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.ink)),
                const SizedBox(height: 1),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: BS.kicker)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          pill,
        ],
      ),
    );
  }
}
