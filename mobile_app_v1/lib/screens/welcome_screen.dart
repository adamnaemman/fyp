import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// v5 screen "0b · Selamat datang": wordmark hero, 3-step card, page dots,
/// MULA SEKARANG / LANGKAU.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.state,
    required this.onStart,
    required this.onSkip,
  });

  final AppState state;
  final VoidCallback onStart;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return BgScaffold(
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 28),
            children: <Widget>[
              Column(
                children: <Widget>[
                  const Wordmark(fontSize: 42),
                  const SizedBox(height: 4),
                  Text(
                    state.t('kicker.smartbag'),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.4,
                      color: BS.kicker,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.t('tagline'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: BS.ink2),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              StepCard(
                kicker: state.t('welcome.how'),
                steps: <List<String>>[
                  <String>[state.t('welcome.s1.t'), state.t('welcome.s1.s')],
                  <String>[state.t('welcome.s2.t'), state.t('welcome.s2.s')],
                  <String>[state.t('welcome.s3.t'), state.t('welcome.s3.s')],
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(color: BS.accent, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(color: BS.switchOff, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(color: BS.switchOff, shape: BoxShape.circle),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              PillButton(label: state.t('welcome.start'), onTap: onStart),
              const SizedBox(height: 12),
              PillButton(label: state.t('welcome.skip'), primary: false, onTap: onSkip),
            ],
          ),
          const Sparkles(),
        ],
      ),
    );
  }
}
