
import 'package:flutter/material.dart';

import 'l10n.dart';
import 'screens/bluetooth_off_screen.dart';
import 'screens/home_shell.dart';
import 'screens/permissions_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/system_permission_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/app_prefs.dart';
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

/// First run: splash -> permissions (0a) -> welcome (0b) -> system permission
/// (0c) -> home shell. Later launches go straight to the shell.
class RootGate extends StatefulWidget {
  const RootGate({super.key, required this.state});

  final AppState state;

  @override
  State<RootGate> createState() => _RootGateState();
}

/// Owns the app-lifecycle hook: on resume the permission status is re-queried
/// (the user may have changed it in Android Settings, or "Only this time" may
/// have expired). The app never assumes a permission is still granted.
class _RootGateState extends State<RootGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.state.refreshPermissions();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (BuildContext context, _) {
        if (!widget.state.onboarded) {
          return OnboardingFlow(state: widget.state);
        }
        return HomeShell(state: widget.state);
      },
    );
  }
}

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key, required this.state});

  final AppState state;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  int _step = 0; // 0 splash, 1 izin akses, 2 selamat datang, 3 izin sistem

  void _go(int step) => setState(() => _step = step);

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    switch (_step) {
      case 0:
        return SplashScreen(onDone: () => _go(1));
      case 1:
        return PermissionsScreen(state: s, onNext: () => _go(2));
      case 2:
        return WelcomeScreen(
          state: s,
          onStart: () => _go(3),
          onSkip: () => s.completeOnboarding(),
        );
      default:
        return SystemPermissionScreen(
          state: s,
          onBack: () => _go(2),
          onDone: () {
            s.completeOnboarding();
          },
        );
    }
  }
}

/// Reusable route helper for the Bluetooth-off screen (0d).
Route<void> bluetoothOffRoute(AppState state) {
  return MaterialPageRoute<void>(builder: (_) => BluetoothOffScreen(state: state));
}

/// Locale helper used across screens.
String langOf(AppState s) => s.lang == L.en ? L.en : L.bm;
