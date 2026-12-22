import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';

/// v5 screen "0 · Splash": wordmark with warm glow, kicker, footer, sparkles.
/// Auto-advances after 1300 ms (tap to skip).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1300), () {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String lang = L.en;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onDone,
      child: BgScaffold(
        child: Stack(
          children: <Widget>[
            const Sparkles(splash: true),
            Column(
              children: <Widget>[
                const Spacer(flex: 33),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Wordmark(fontSize: 46),
                      const SizedBox(height: 4),
                      Text(
                        L.t('kicker.smartbag', lang),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 3.2,
                          color: BS.kicker,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(flex: 40),
                Text(
                  L.t('splash.footer', lang),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.4,
                    color: BS.footer,
                  ),
                ),
                const SizedBox(height: 36),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Builds a text style for the language of [state] (kept for other screens).
TextStyle bsText(AppState state, double size, {Color color = BS.ink, FontWeight weight = FontWeight.w400}) {
  return TextStyle(fontSize: size, color: color, fontWeight: weight, fontFamily: 'Poppins');
}
