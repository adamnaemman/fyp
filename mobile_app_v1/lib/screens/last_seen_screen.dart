import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';
import '../widgets/tour_overlay.dart';
import 'change_location_screen.dart';
import 'location_map_screen.dart';

/// v5 screen "2f · Lokasi terakhir (GPS)": phone-GPS checkpoint for an item.
class LastSeenScreen extends StatelessWidget {
  const LastSeenScreen({super.key, required this.state, required this.itemName});

  final AppState state;
  final String itemName;

  void _tourNext(BuildContext context) {
    state.setTourStep(null);
    goTab(context, 0);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext ctx, _) {
        final LastSeenLocation? last = state.lastSeenFor(itemName);
        if (last == null) {
          return BgScaffold(
            bottom: BottomNav(state: state, active: 2),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ScreenHeader(
                    title: state.t('lastSeen.title'),
                    titleSize: 27,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 20),
                  if (state.locationUnavailable) ...<Widget>[
                    Text(
                      state.t('lastSeen.unavailableT'),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.ink),
                    ),
                    const SizedBox(height: 6),
                    Text(state.t('lastSeen.unavailableB'), style: const TextStyle(color: BS.ink2, height: 1.5)),
                  ] else
                    Text(state.t('lastSeen.noneYet'), style: const TextStyle(color: BS.ink2, height: 1.5)),
                ],
              ),
            ),
          );
        }
        final DateTime now = state.now;
        final String hm = L.clock(last.time);
        final String suffix = '${L.dayPart(last.time, state.lang)} · ${L.dayWord(last.time, state.lang, now: now)}';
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
                        title: state.t('lastSeen.title'),
                        subtitle: state.t('lastSeen.sub', args: <String, String>{
                          'name': itemName,
                          'm': '${last.accuracyM}',
                        }),
                        titleSize: 27,
                        onBack: () => Navigator.of(ctx).maybePop(),
                      ),
                      const SizedBox(height: 12),
                      if (last.approximate) ...<Widget>[
                        Container(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                          decoration: BoxDecoration(
                            color: BS.warnTint,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Icon(Icons.warning_amber_rounded, size: 18, color: BS.kicker),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  state.t('lastSeen.approxWarn'),
                                  style: const TextStyle(fontSize: 12, color: BS.ink, height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      GlassCard(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                        onTap: () => Navigator.of(ctx).push(
                          MaterialPageRoute<void>(builder: (_) => LocationMapScreen(state: state, itemName: itemName)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Kicker(state.t('lastSeen.kicker', args: <String, String>{'m': '${last.accuracyM}'})),
                            const SizedBox(height: 8),
                            const MapCard(height: 104, ring: 88, pin: 36),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    last.label,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: BS.ink),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                PillTag.alert('${last.distanceKm} km'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              state.t('lastSeen.autoRecorded', args: <String, String>{
                                'time': '${L.clock(last.time)} ${L.dayPart(last.time, state.lang)}',
                              }),
                              style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      GlassCard(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                Expanded(child: Kicker(state.t('lastSeen.lastSeenKicker'))),
                                const SizedBox(width: 8),
                                PillTag.alert(state.t('lastSeen.missing')),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  hm,
                                  style: const TextStyle(fontFamily: 'SonsieOne', fontSize: 30, color: BS.ink, height: 1.2),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    suffix,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: BS.kicker),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Sep(),
                            InfoRow(
                              label: state.t('lastSeen.reason'),
                              value: state.t('lastSeen.reasonValue', args: <String, String>{'n': '${last.reasonSeconds}'}),
                            ),
                            const Sep(),
                            InfoRow(
                              label: state.t('lastSeen.distanceNow'),
                              value: state.t('lastSeen.distanceValue', args: <String, String>{'d': '${last.distanceKm}'}),
                              valueColor: BS.accent,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      NoteCard(title: state.t('lastSeen.limits'), body: state.t('lastSeen.limitsBody')),
                      const SizedBox(height: 12),
                      PillButton(
                        label: state.t('lastSeen.openMaps'),
                        onTap: () async {
                          final bool ok = await state.openUrl(state.mapsUri(last));
                          if (!ok && ctx.mounted) {
                            // No maps app: copy the link instead.
                            await Clipboard.setData(ClipboardData(text: state.mapsUri(last).toString()));
                            if (ctx.mounted) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(content: Text(state.t('lastSeen.copied'))),
                              );
                            }
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                      PillButton(
                        label: state.t('lastSeen.update'),
                        primary: false,
                        onTap: () => Navigator.of(ctx).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ChangeLocationScreen(state: state, itemName: itemName),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Sparkles(),
                ],
              ),
            ),
            if (state.tourStep == 4)
              TourOverlay(
                state: state,
                step: 4,
                onNext: () => _tourNext(context),
                onSkip: () => state.setTourStep(null),
              ),
          ],
        );
      },
    );
  }
}

/// Used by 2h/3 → 2f entry points when no GPS checkpoint exists yet.
class NoCheckpointHint extends StatelessWidget {
  const NoCheckpointHint({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontSize: 12, color: BS.ink2));
  }
}
