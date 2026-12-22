
import 'dart:async';

import 'package:flutter/material.dart';

import 'l10n.dart';
import 'screens/bluetooth_off_screen.dart';
import 'screens/home_shell.dart';
import 'screens/permissions_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/app_prefs.dart';
import 'services/permission_service.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppPrefs prefs = await AppPrefs.load();
  runApp(BagSenseApp(state: AppState(prefs: prefs)));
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
      home: RootGate(state: state),
    );
  }
}

/// The startup gate. Order is always:
///
/// 1. Splash — ALWAYS shown on every cold start for at least 1.5 s (settings
///    and flags load behind it). No saved flag can skip it.
/// 2. Onboarding slider — only when the onboarding-seen flag is false (first
///    launch) or the user opened "Show intro again" from Settings. Its last
///    page (GET STARTED) also asks for Location + Nearby devices.
/// 3. Permissions screen — only AFTER onboarding, and only when a required
///    permission is missing (Location always; Nearby devices only in real-BLE
///    mode, never in simulator mode). If onboarding already got them granted
///    this screen is skipped.
/// 4. Home (Bag tab).
///
/// NOT NOW on the permissions screen continues to Home; the feature that
/// needs the permission asks again when it is used.
class RootGate extends StatefulWidget {
  const RootGate({super.key, required this.state});

  final AppState state;

  /// Minimum time the splash stays on screen.
  static const Duration splashMin = Duration(milliseconds: 1500);

  @override
  State<RootGate> createState() => _RootGateState();
}

enum _Gate { splash, onboarding, permissions, home }

/// Owns the app-lifecycle hook: on resume the permission status is re-queried
/// (the user may have changed it in Android Settings, or "Only this time" may
/// have expired). The app never assumes a permission is still granted.
class _RootGateState extends State<RootGate> with WidgetsBindingObserver {
  _Gate _gate = _Gate.splash;
  Timer? _splashTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.state.addListener(_onStateChanged);
    // Flags were loaded in main() before runApp; permissions refresh in the
    // background while the splash is visible.
    unawaited(widget.state.refreshPermissions());
    _splashTimer = Timer(RootGate.splashMin, _onSplashDone);
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    widget.state.removeListener(_onStateChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.state.refreshPermissions();
    }
  }

  Future<void> _onSplashDone() async {
    // Guarantee fresh permission status before deciding the next step.
    await widget.state.refreshPermissions();
    if (!mounted) return;
    final AppState s = widget.state;
    setState(() {
      if (!s.onboarded) {
        _gate = _Gate.onboarding;
      } else {
        _gate = _gateAfterOnboarding();
      }
    });
  }

  /// Permissions screen only when a required permission is missing.
  _Gate _gateAfterOnboarding() {
    final AppState s = widget.state;
    final bool locationOk = s.permGranted(AppPerm.location);
    final bool nearbyOk = !s.requiresNearby || s.nearbyGranted;
    return (locationOk && nearbyOk) ? _Gate.home : _Gate.permissions;
  }

  void _onStateChanged() {
    if (!mounted) return;
    final AppState s = widget.state;
    if (s.introRequested && (_gate == _Gate.home || _gate == _Gate.permissions)) {
      // Settings → "Show intro again"
      setState(() => _gate = _Gate.onboarding);
      return;
    }
    if (_gate == _Gate.onboarding && s.onboarded && !s.introRequested) {
      // Onboarding finished (or skipped): permissions gate, then home.
      setState(() => _gate = _gateAfterOnboarding());
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    switch (_gate) {
      case _Gate.splash:
        // The timer above always runs the full minimum; tap does not skip.
        return const SplashScreen(onDone: _noop);
      case _Gate.onboarding:
        return WelcomeScreen(
          state: s,
          // Last page: GET STARTED asks for the permissions, then finishes the
          // onboarding. If they end up granted the permissions screen is
          // skipped by the gate below.
          onStart: () async {
            await s.requestNearbyAndLocation();
            s.completeOnboarding();
          },
          onSkip: s.completeOnboarding,
        );
      case _Gate.permissions:
        return PermissionsScreen(
          state: s,
          onNext: () {
            if (mounted) setState(() => _gate = _Gate.home);
          },
        );
      case _Gate.home:
        return HomeShell(state: s);
    }
  }
}

void _noop() {}

/// Reusable route helper for the Bluetooth-off screen (0d).
Route<void> bluetoothOffRoute(AppState state) {
  return MaterialPageRoute<void>(builder: (_) => BluetoothOffScreen(state: state));
}

/// Locale helper used across screens.
String langOf(AppState s) => s.lang == L.en ? L.en : L.bm;
