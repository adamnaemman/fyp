import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'system_permission_screen.dart';

/// v5 screen "0d · Bluetooth mati": explains how to turn Bluetooth + location
/// on. Reached from the Connect tab when the adapter is off.
class BluetoothOffScreen extends StatelessWidget {
  const BluetoothOffScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return BgScaffold(
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
            children: <Widget>[
              ScreenHeader(
                title: state.t('bt.title'),
                subtitle: state.t('bt.sub'),
                titleSize: 27,
                onBack: () {
                  state.setBtOff(false);
                  Navigator.of(context).maybePop();
                },
              ),
              const SizedBox(height: 12),
              Column(
                children: <Widget>[
                  Container(
                    width: 100,
                    height: 100,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: BS.peach,
                      borderRadius: BorderRadius.circular(40),
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                    child: const Text(
                      '!',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w700,
                        color: BS.accent,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.t('bt.heading'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.t('bt.body'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: BS.ink2),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              StepCard(
                kicker: state.t('bt.how'),
                steps: <List<String>>[
                  <String>[state.t('bt.s1.t'), state.t('bt.s1.s')],
                  <String>[state.t('bt.s2.t'), state.t('bt.s2.s')],
                  <String>[state.t('bt.s3.t'), state.t('bt.s3.s')],
                ],
              ),
              const SizedBox(height: 12),
              PillButton(
                label: state.t('bt.open'),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SystemPermissionScreen(
                        state: state,
                        onDone: () => Navigator.of(context).maybePop(),
                        onBack: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              PillButton(
                label: state.t('bt.retry'),
                primary: false,
                onTap: () {
                  state.setBtOff(false);
                  Navigator.of(context).maybePop();
                },
              ),
            ],
          ),
          const Sparkles(),
        ],
      ),
    );
  }
}
