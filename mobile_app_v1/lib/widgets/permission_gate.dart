import 'package:flutter/material.dart';

import '../services/permission_service.dart';
import '../state/app_state.dart';
import '../theme.dart';

/// Explains why a permission is needed and offers CUBA LAGI / BUKA TETAPAN.
///
/// Returns true when the permission ends up granted or limited.
/// Used by the features that need a permission (scan, camera) — the rest of
/// the app keeps working when the user refuses.
Future<bool> ensurePermission(
  BuildContext context,
  AppState state,
  AppPerm perm, {
  bool retried = false,
}) async {
  final PermStatus before = state.permStatusFor(perm);
  if (before == PermStatus.granted || before == PermStatus.limited) return true;

  final String title = state.t('perm.block.${perm.name}.t');
  final String body = state.t('perm.block.${perm.name}.b');
  final bool blocked = before == PermStatus.permanentlyDenied;

  final bool? retry = await showDialog<bool>(
    context: context,
    builder: (BuildContext ctx) => AlertDialog(
      backgroundColor: BS.card,
      titlePadding: const EdgeInsets.fromLTRB(22, 20, 22, 6),
      contentPadding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
      actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.ink)),
      content: Text(body, style: const TextStyle(fontSize: 13, color: BS.ink2, height: 1.5)),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(state.t('perm.close'), style: const TextStyle(color: BS.ink2, fontWeight: FontWeight.w600)),
        ),
        if (blocked)
          TextButton(
            onPressed: () async {
              await state.openSystemSettings();
              if (ctx.mounted) Navigator.pop(ctx, false);
            },
            child: Text(state.t('perm.openSettings'), style: const TextStyle(color: BS.accent, fontWeight: FontWeight.w600)),
          )
        else ...<Widget>[
          TextButton(
            onPressed: () async {
              await state.openSystemSettings();
              if (ctx.mounted) Navigator.pop(ctx, false);
            },
            child: Text(state.t('perm.openSettings'), style: const TextStyle(color: BS.ink2, fontWeight: FontWeight.w600)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: BS.accent, foregroundColor: BS.textOnPrimary),
            onPressed: () async {
              final PermStatus after = await state.requestPermission(perm);
              final bool ok = after == PermStatus.granted || after == PermStatus.limited;
              if (ctx.mounted) Navigator.pop(ctx, ok);
              if (!ok && ctx.mounted) {
                // Denied (maybe for good): explain again, now with settings.
                await ensurePermission(context, state, perm, retried: true);
              }
            },
            child: Text(state.t('perm.tryAgain')),
          ),
        ],
      ],
    ),
  );
  if (retry == true) return true;
  final PermStatus after = state.permStatusFor(perm);
  return after == PermStatus.granted || after == PermStatus.limited;
}
