import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';

/// Onboarding welcome (v5 screen "0b · Selamat datang"), opened once before
/// the shell the first time the app runs.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.state, required this.onDone});

  final AppState state;

  /// startTour = true -> go to the shell and show the 4-step tour overlay.
  final void Function(bool startTour) onDone;

  @override
  Widget build(BuildContext context) {
    return BgScaffold(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
        children: [
          Kicker(state.t('kicker.smartbag')),
          const SizedBox(height: 8),
          const Wordmark(fontSize: 44),
          const SizedBox(height: 6),
          Text(state.t('tagline'), style: const TextStyle(fontSize: 14, color: BS.ink2, height: 1.4)),
          const SizedBox(height: 18),
          Center(child: Image.asset('assets/img/bag3d.png', height: 170, fit: BoxFit.contain)),
          const SizedBox(height: 16),
          _Point(icon: Icons.check_circle_rounded, text: state.t('welcome.p1')),
          _Point(icon: Icons.location_on_rounded, text: state.t('welcome.p2')),
          _Point(icon: Icons.auto_awesome_rounded, text: state.t('welcome.p3')),
          const SizedBox(height: 14),
          Text(state.t('welcome.body'), style: const TextStyle(fontSize: 12.5, color: BS.ink2, height: 1.45)),
          const SizedBox(height: 22),
          PillButton(label: state.t('welcome.start'), onTap: () => onDone(true)),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => onDone(false),
              child: Text(
                state.t('welcome.skip'),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.ink2, letterSpacing: 1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      radius: 20,
      child: Row(
        children: [
          RoundIcon(icon: icon, bg: BS.chip, fg: BS.kicker, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: BS.ink)),
          ),
        ],
      ),
    );
  }
}
