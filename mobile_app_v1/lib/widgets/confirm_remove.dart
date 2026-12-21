import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';

/// Confirmation dialog shown before an item is removed (checklist swipe,
/// list long-press, and the item detail button all use this).
Future<bool> confirmRemoveItem(BuildContext context, AppState state, String itemName) async {
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (BuildContext ctx) => AlertDialog(
      title: Text(state.t('remove.title'),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: BS.ink)),
      content: Text(
        state.t('remove.body', args: <String, String>{'name': itemName}),
        style: const TextStyle(fontSize: 13.5, height: 1.4, color: BS.ink2),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(state.t('cancel'), style: const TextStyle(color: BS.ink2, fontWeight: FontWeight.w600)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(state.t('remove.confirm'),
              style: const TextStyle(color: BS.alert, fontWeight: FontWeight.w700)),
        ),
      ],
    ),
  );
  return ok ?? false;
}
