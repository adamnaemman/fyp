import 'dart:async';

import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

void main() {
  runApp(BagSenseApp(state: AppState()));
}

class BagSenseApp extends StatelessWidget {
  const BagSenseApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BagSense',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: SplashGate(state: state),
    );
  }
}

/// Brand splash for ~1.5 s, then Welcome (first run) or the home shell.
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.state});

  final AppState state;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _ready = false;
  bool _started = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (BuildContext context, _) {
        if (!_ready) {
          return BgScaffold(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Wordmark(fontSize: 46),
                  const SizedBox(height: 8),
                  Text(
                    widget.state.t('tagline'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: BS.ink2),
                  ),
                ],
              ),
            ),
          );
        }
        final bool showWelcome = !widget.state.tourSeen && !_started;
        if (showWelcome) {
          return WelcomeScreen(
            state: widget.state,
            onDone: (bool startTour) {
              if (startTour) {
                setState(() => _started = true);
              } else {
                widget.state.setTourSeen(true);
              }
            },
          );
        }
        return HomeShell(
          state: widget.state,
          showTour: _started && !widget.state.tourSeen,
        );
      },
    );
  }
}
