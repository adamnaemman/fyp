import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';

/// Four-step tour bubble shown over the shell (first run and from Settings).
class TourOverlay extends StatefulWidget {
  const TourOverlay({super.key, required this.state, required this.onDone});

  final AppState state;
  final VoidCallback onDone;

  @override
  State<TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends State<TourOverlay> {
  int _step = 1;

  @override
  Widget build(BuildContext context) {
    final String lang = widget.state.lang;
    final bool last = _step == 4;
    return Positioned.fill(
      child: Material(
        color: const Color(0x732A160C),
        child: SafeArea(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: GlassCard(
                color: const Color(0xF7FFFDF8),
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L.t('tour.$_step', lang),
                      style: const TextStyle(fontSize: 15, height: 1.4, color: BS.ink, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text('$_step/4',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.kicker)),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            widget.state.setTourSeen(true);
                            widget.onDone();
                          },
                          child: Text(L.t('tour.skip', lang),
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF8A6A55))),
                        ),
                        const SizedBox(width: 4),
                        SizedBox(
                          width: 136,
                          height: 36,
                          child: PillButton(
                            label: last ? L.t('tour.done', lang) : L.t('tour.next', lang),
                            height: 36,
                            onTap: () {
                              if (last) {
                                widget.state.setTourSeen(true);
                                widget.onDone();
                              } else {
                                setState(() => _step++);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
