import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';

/// Signal strength bars (1..4) from an RSSI value in dBm.
class SignalBars extends StatelessWidget {
  const SignalBars({super.key, required this.rssi, this.color = BS.coral});

  final int rssi;
  final Color color;

  int get _bars {
    if (rssi >= -50) return 4;
    if (rssi >= -60) return 3;
    if (rssi >= -70) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final int n = _bars;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(4, (int i) {
        final bool on = i < n;
        return Container(
          width: 4,
          height: 6.0 + i * 4,
          margin: const EdgeInsets.only(right: 3),
          decoration: BoxDecoration(
            color: on ? color : const Color(0xFFEADFD4),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

/// Simple "label ..... value" row used on detail and settings cards.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: const TextStyle(fontSize: 12.5, color: BS.ink2)),
          ),
          Expanded(
            flex: 3,
            child: Text(value,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 12.5, color: BS.ink, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet that lets the user move an item to another pocket.
Future<void> showPocketPicker(BuildContext context, AppState state, String itemName) async {
  final String? picked = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (BuildContext ctx) {
      return Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: BS.bgTop, borderRadius: BorderRadius.circular(28)),
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(state.t('lastSeen.pickPocket'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.ink)),
            const SizedBox(height: 10),
            for (final String p in AppState.kPockets)
              GlassCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                radius: 18,
                onTap: () => Navigator.pop(ctx, p),
                child: Row(
                  children: [
                    const Icon(Icons.inventory_2_rounded, size: 20, color: BS.coral),
                    const SizedBox(width: 10),
                    Text(state.t('pocket.$p.place'), style: const TextStyle(fontSize: 14, color: BS.ink)),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
  if (picked != null) {
    state.changePocket(itemName, picked);
  }
}
