import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';

/// 4-step tour bubble (FigCraft T1–T4): dim layer + white glass bubble at the
/// per-step y position with "n/4 · Langkau · Seterusnya".
class TourOverlay extends StatelessWidget {
  const TourOverlay({
    super.key,
    required this.state,
    required this.step,
    required this.onNext,
    required this.onSkip,
  });

  final AppState state;
  final int step;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  double get _top {
    switch (step) {
      case 1:
      case 2:
        return 392;
      case 3:
        return 560;
      default:
        return 470;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: const Color(0x8C2A160C),
        child: Stack(
          children: <Widget>[
            Positioned(
              left: 45,
              right: 45,
              top: _top,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xF7FFFDF8),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white, width: 1),
                  boxShadow: const <BoxShadow>[
                    BoxShadow(color: BS.shadowWarm, blurRadius: 18, offset: Offset(0, 6)),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      state.t('tour.$step'),
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color: BS.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Text(
                          '$step/4',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.kicker),
                        ),
                        const Spacer(),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onSkip,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                            child: Text(
                              state.t('tour.skip'),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.ink2),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: onNext,
                          child: Container(
                            height: 30,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: <Color>[BS.coral, BS.coralSoft],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              state.t('tour.next'),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: BS.textOnPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
