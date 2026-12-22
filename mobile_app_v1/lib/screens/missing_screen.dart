import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/nav_bar.dart';
import '../widgets/tour_overlay.dart';
import 'last_seen_screen.dart';
import 'loading_screen.dart';

/// v5 screen "3 · Missing item": alert card, GPS checkpoint card, scan again.
class MissingScreen extends StatelessWidget {
  const MissingScreen({super.key, required this.state, required this.itemName});

  final AppState state;
  final String itemName;

  void _scanAgain(BuildContext context) {
    if (state.isConnected) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => LoadingScreen(state: state)),
      );
    } else {
      goTab(context, 0);
    }
  }

  void _tourNext(BuildContext context) {
    state.setTourStep(4);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LastSeenScreen(state: state, itemName: itemName)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext ctx, _) {
        final Item? item = state.itemByName(itemName);
        if (item == null) {
          return const BgScaffold(child: SizedBox.shrink());
        }
        final LastSeenLocation? last = state.lastSeenFor(itemName);
        final DateTime? sync = state.lastSync;
        return Stack(
          children: <Widget>[
            BgScaffold(
              bottom: BottomNav(state: state, active: 2),
              child: Stack(
                children: <Widget>[
                  ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: <Widget>[
                      ScreenHeader(
                        title: state.t('missing.title'),
                        subtitle: state.t('missing.lastScan', args: <String, String>{
                          'time': sync == null ? L.clock(state.now) : L.clock(sync),
                        }),
                        subtitleSize: 14,
                      ),
                      const SizedBox(height: 12),
                      GlassCard(
                        padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
                        color: const Color(0xE6FFEDE4),
                        borderColor: const Color(0xA6F27267),
                        onTap: () => goTab(context, 2),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.name.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                                color: BS.alert,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              state.t('missing.notDetected'),
                              style: const TextStyle(fontSize: 14, color: BS.ink2),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              last == null
                                  ? state.t('item.neverRead')
                                  : state.t('missing.lastSeenAt', args: <String, String>{
                                      'time': '${L.clock(last.time)} ${L.dayPart(last.time, state.lang)}',
                                      'place': last.shortPlace,
                                    }),
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.ink),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (last != null)
                        GlassCard(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                          onTap: () => Navigator.of(ctx).push(
                            MaterialPageRoute<void>(
                              builder: (_) => LastSeenScreen(state: state, itemName: item.name),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                state.t('missing.gpsKicker'),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                  color: BS.ink2,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                state.t('missing.gpsLine', args: <String, String>{
                                  'place': last.shortPlace,
                                  'time': '${L.clock(last.time)} ${L.dayPart(last.time, state.lang)}',
                                  'm': '${last.accuracyM}',
                                }),
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: BS.ink),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 18),
                      PillButton(
                        label: state.t('missing.scanAgain'),
                        busy: state.inventoryBusy,
                        onTap: state.inventoryBusy ? null : () => _scanAgain(context),
                      ),
                    ],
                  ),
                  const Sparkles(),
                ],
              ),
            ),
            if (state.tourStep == 3)
              TourOverlay(
                state: state,
                step: 3,
                onNext: () => _tourNext(context),
                onSkip: () => state.setTourStep(null),
              ),
          ],
        );
      },
    );
  }
}
