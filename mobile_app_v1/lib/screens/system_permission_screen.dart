import 'package:flutter/material.dart';

import '../services/permission_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// v5 screen "0c · Izin sistem": the REAL permission results (no imitation
/// dialog). Rows come from the status re-queried after every dialog and on
/// resume. "TERUSKAN" is always enabled — only the feature that needs a
/// missing permission is blocked later, with an explanation + CUBA LAGI /
/// BUKA TETAPAN.
class SystemPermissionScreen extends StatelessWidget {
  const SystemPermissionScreen({
    super.key,
    required this.state,
    required this.onDone,
    this.onBack,
  });

  final AppState state;
  final VoidCallback onDone;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final PermStatus nearby = state.permStatusFor(AppPerm.nearby);
        final PermStatus location = state.permStatusFor(AppPerm.location);
        final PermStatus camera = state.permStatusFor(AppPerm.camera);
        final PermStatus notif = state.permStatusFor(AppPerm.notifications);
        final bool anyBlocked = <PermStatus>[nearby, location, camera, notif]
            .any((PermStatus s) => s == PermStatus.permanentlyDenied);
        return BgScaffold(
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                children: <Widget>[
                  ScreenHeader(
                    title: state.t('sys.title'),
                    subtitle: state.t('sys.subReal'),
                    titleSize: 27,
                    onBack: onBack ?? () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Column(
                      children: <Widget>[
                        _PermRow(
                          state: state,
                          perm: AppPerm.nearby,
                          badge: 'BT',
                          title: state.t('perm.bt'),
                          subtitle: state.t('perm.bt.sub'),
                          status: nearby,
                          showSimNote: !state.requiresNearby,
                        ),
                        const Sep(margin: EdgeInsets.symmetric(horizontal: 18)),
                        _PermRow(
                          state: state,
                          perm: AppPerm.location,
                          badge: 'GPS',
                          title: state.t('perm.gps'),
                          subtitle: state.t('perm.gps.sub'),
                          status: location,
                        ),
                        const Sep(margin: EdgeInsets.symmetric(horizontal: 18)),
                        _PermRow(
                          state: state,
                          perm: AppPerm.camera,
                          badge: 'CAM',
                          title: state.t('perm.camera'),
                          subtitle: state.t('perm.camera.sub'),
                          status: camera,
                          footnote: state.t('sys.cameraNote'),
                        ),
                        const Sep(margin: EdgeInsets.symmetric(horizontal: 18)),
                        _PermRow(
                          state: state,
                          perm: AppPerm.notifications,
                          badge: 'ALT',
                          title: state.t('perm.notif'),
                          subtitle: state.t('perm.notif.sub'),
                          status: notif,
                          footnote: state.t('sys.notifNote'),
                        ),
                      ],
                    ),
                  ),
                  if (location == PermStatus.limited) ...<Widget>[
                    const SizedBox(height: 12),
                    NoteCard(
                      title: state.t('sys.approxTitle'),
                      body: state.t('sys.approxBody'),
                    ),
                  ],
                  if (!state.permissionsSimulated) ...<Widget>[
                    const SizedBox(height: 12),
                    NoteCard(title: state.t('sys.noteTitle'), body: state.t('sys.noteBody')),
                  ],
                  const SizedBox(height: 16),
                  PillButton(label: state.t('sys.continue'), onTap: onDone),
                  if (anyBlocked) ...<Widget>[
                    const SizedBox(height: 12),
                    PillButton(
                      label: state.t('perm.openSettings'),
                      primary: false,
                      onTap: () => state.openSystemSettings(),
                    ),
                  ],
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

class _PermRow extends StatelessWidget {
  const _PermRow({
    required this.state,
    required this.perm,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.status,
    this.footnote,
    this.showSimNote = false,
  });

  final AppState state;
  final AppPerm perm;
  final String badge;
  final String title;
  final String subtitle;
  final PermStatus status;
  final String? footnote;
  final bool showSimNote;

  @override
  Widget build(BuildContext context) {
    final bool ok = status == PermStatus.granted;
    final bool limited = status == PermStatus.limited;
    final bool blocked = status == PermStatus.permanentlyDenied;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          GlyphBadge(
            badge,
            size: 38,
            bg: ok ? BS.coralSoft : BS.peach,
            fg: ok ? BS.textOnPrimary : BS.ink,
            fontSize: 11,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: BS.ink)),
                    ),
                    if (ok)
                      PillTag.ok(state.t('perm.active'))
                    else if (limited)
                      PillTag.warn(state.t('perm.limited'))
                    else
                      PillTag.alert(state.t('perm.required')),
                  ],
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: BS.ink2)),
                if (footnote != null) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(footnote!, style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.4)),
                ],
                if (showSimNote) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(state.t('sys.simNote'), style: const TextStyle(fontSize: 11, color: BS.ink2)),
                ],
                if (!ok && !limited) ...<Widget>[
                  const SizedBox(height: 4),
                  if (blocked)
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 40),
                      ),
                      onPressed: () => state.openSystemSettings(),
                      child: Text(
                        state.t('perm.openSettings'),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.accent),
                      ),
                    )
                  else
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 40),
                      ),
                      onPressed: () => state.requestPermission(perm),
                      child: Text(
                        state.t('sys.grant'),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.accent),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
