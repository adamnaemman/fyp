import 'package:flutter/material.dart';

import '../services/permission_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Permissions screen — shown only AFTER onboarding and only when a required
/// permission is missing (Location always; Nearby devices only in real-BLE
/// mode, never in simulator mode).
///
/// Each card shows the REAL state of that permission:
/// Granted / Needed / Denied / Not needed (simulator mode).
/// "Active" never appears before the permission is actually granted.
/// If a permission is permanently denied an "Open settings" button is shown.
/// "NOT NOW" continues to Home; the feature that needs the permission asks
/// again when it is used.
class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key, required this.state, required this.onNext});

  final AppState state;
  final VoidCallback onNext;

  /// Real label for one permission (EN / BM via [AppState.t]).
  String _label(AppPerm perm, PermStatus st) {
    if (perm == AppPerm.nearby && !state.requiresNearby) {
      return state.t('perm.notNeeded'); // simulator mode
    }
    switch (st) {
      case PermStatus.granted:
        return state.t('perm.granted');
      case PermStatus.limited:
        return state.t('perm.limited');
      case PermStatus.denied:
      case PermStatus.permanentlyDenied:
        return state.t('perm.denied');
      case PermStatus.notAsked:
        return state.t('perm.required');
    }
  }

  Widget _pill(AppPerm perm, PermStatus st) {
    if (perm == AppPerm.nearby && !state.requiresNearby) {
      return PillTag(_label(perm, st), bg: BS.peach, fg: BS.ink2);
    }
    switch (st) {
      case PermStatus.granted:
        return PillTag.ok(_label(perm, st));
      case PermStatus.limited:
        return PillTag.warn(_label(perm, st));
      case PermStatus.denied:
      case PermStatus.permanentlyDenied:
        return PillTag.alert(_label(perm, st));
      case PermStatus.notAsked:
        return PillTag.warn(_label(perm, st));
    }
  }

  Future<void> _allowAll(BuildContext context) async {
    await state.requestNearbyAndLocation();
    onNext();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final PermStatus nearby = state.permStatusFor(AppPerm.nearby);
        final PermStatus location = state.permStatusFor(AppPerm.location);
        final bool anyBlocked = (state.requiresNearby && nearby == PermStatus.permanentlyDenied) ||
            location == PermStatus.permanentlyDenied;
        final bool btOn = state.btAdapterOn;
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
                    pill: _pill(AppPerm.nearby, nearby),
                    onTap: () {
                      if (!state.requiresNearby) return; // simulator: nothing to ask
                      state.requestPermission(AppPerm.nearby);
                    },
                  ),
                  const SizedBox(height: 12),
                  _PermCard(
                    badge: 'GPS',
                    badgeBg: BS.peach,
                    badgeFg: BS.ink,
                    title: state.t('perm.gps'),
                    subtitle: state.t('perm.gps.sub'),
                    pill: _pill(AppPerm.location, location),
                    onTap: () => state.requestPermission(AppPerm.location),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.t('perm.stayNote'),
                    style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.5),
                  ),
                  if (!state.requiresNearby) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(
                      state.t('perm.simNote'),
                      style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.5),
                    ),
                  ],
                  const SizedBox(height: 12),
                  NoteCard(title: state.t('perm.why'), body: state.t('perm.why.body')),
                  const SizedBox(height: 16),
                  if (anyBlocked) ...<Widget>[
                    PillButton(
                      label: state.t('perm.openSettings'),
                      onTap: () => state.openSystemSettings(),
                    ),
                    const SizedBox(height: 12),
                    PillButton(
                      label: state.t('perm.allowAll'),
                      primary: false,
                      onTap: () => _allowAll(context),
                    ),
                  ] else
                    PillButton(
                      label: state.t('perm.allowAll'),
                      onTap: () => _allowAll(context),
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
    final Widget content = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
    if (onTap == null) return GlassCard(padding: EdgeInsets.zero, child: content);
    return GlassCard(padding: EdgeInsets.zero, onTap: onTap, child: content);
  }
}
