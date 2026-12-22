import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/nav_bar.dart';
import '../widgets/tour_overlay.dart';
import 'last_seen_screen.dart';
import 'loading_screen.dart';

/// v5 screen "3 · Missing item": alert card for one missing item, the other
/// missing items (several are handled), the GPS checkpoint card and scan
/// again. [itemName] defaults to the first missing item.
class MissingScreen extends StatelessWidget {
  const MissingScreen({super.key, required this.state, this.itemName});

  final AppState state;
  final String? itemName;

  void _scanAgain(BuildContext context) {
    if (state.isConnected) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => LoadingScreen(state: state)),
      );
    } else {
      goTab(context, 0);
    }
  }

  void _tourNext(BuildContext context, String name) {
    state.setTourStep(4);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LastSeenScreen(state: state, itemName: name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext ctx, _) {
        final List<Item> missing = state.missingItems;
        final Item? primary = itemName != null ? state.itemByName(itemName!) : (missing.isEmpty ? null : missing.first);
        if (primary == null) {
          return BgScaffold(
            bottom: BottomNav(state: state, active: 0),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ScreenHeader(title: state.t('missing.title')),
                  const SizedBox(height: 16),
                  Text(state.t('checklist.noMissing'), style: const TextStyle(fontSize: 14, color: BS.ink2)),
                ],
              ),
            ),
          );
        }
        final LastSeenLocation? last = state.lastSeenFor(primary.name);
        final DateTime? sync = state.lastSync;
        final List<Item> others = missing.where((Item i) => i.name != primary.name).toList(growable: false);
        return Stack(
          children: <Widget>[
            BgScaffold(
              bottom: BottomNav(state: state, active: 0),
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
                        onTap: () => goTab(context, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              primary.name.toUpperCase(),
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
                      if (others.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 12),
                        GlassCard(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                state.t('missing.othersT', args: <String, String>{'n': '${others.length}'}),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                  color: BS.ink2,
                                ),
                              ),
                              const SizedBox(height: 8),
                              for (int i = 0; i < others.length; i++) ...<Widget>[
                                if (i > 0) const Sep(),
                                InkWell(
                                  onTap: () => Navigator.of(ctx).pushReplacement(
                                    MaterialPageRoute<void>(
                                      builder: (_) => MissingScreen(state: state, itemName: others[i].name),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    child: Row(
                                      children: <Widget>[
                                        const Icon(Icons.close_rounded, size: 15, color: BS.alert),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            others[i].name,
                                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: BS.ink),
                                          ),
                                        ),
                                        const Icon(Icons.chevron_right_rounded, size: 18, color: BS.inkMuted),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      if (last != null)
                        GlassCard(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                          onTap: () => Navigator.of(ctx).push(
                            MaterialPageRoute<void>(
                              builder: (_) => LastSeenScreen(state: state, itemName: primary.name),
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
                        )
                      else
                        GlassCard(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                state.t('lastSeen.unavailableT'),
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: BS.ink),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                state.t('lastSeen.unavailableB'),
                                style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.4),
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
                onNext: () => _tourNext(context, primary.name),
                onSkip: () => state.setTourStep(null),
              ),
          ],
        );
      },
    );
  }
}
