import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';
import '../widgets/tour_overlay.dart';

/// Find → Last location: where a missing item was last detected (phone GPS).
///
/// One job: show the saved checkpoint. Buttons are "Open in Google Maps" and
/// "Scan again" — this screen never opens the pocket picker (pockets belong to
/// the Pocket map). Uses the shared item status: missing/present and the last
/// seen time come from the same latest scan as the Bag tab.
class LastSeenScreen extends StatelessWidget {
  const LastSeenScreen({super.key, required this.state, required this.itemName});

  final AppState state;
  final String itemName;

  void _tourNext(BuildContext context) {
    state.setTourStep(null);
    goTab(context, 0);
  }

  Future<void> _scanAgain(BuildContext context) async {
    final bool ok = await state.requestFindScan();
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.t('find.scanNeedsBag'))),
      );
    }
  }

  Widget _warn(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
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
              child: Text(text, style: const TextStyle(fontSize: 12, color: BS.ink, height: 1.4)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stateCard(BuildContext ctx, String title, String body) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.ink)),
          const SizedBox(height: 6),
          Text(body, style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.5)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext ctx, _) {
        final Item? item = state.itemByName(itemName);
        final LastSeenLocation? last = state.lastSeenFor(itemName);
        final bool gpsOn = state.gpsGranted;
        final DateTime? seenAt = item?.lastSeen;
        final DateTime? scanAt = state.findLastScan;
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
                        subtitle: last != null
                            ? state.t('lastSeen.sub', args: <String, String>{
                                'name': itemName,
                                'm': '${last.accuracyM}',
                              })
                            : itemName,
                        titleSize: 27,
                        onBack: () => Navigator.of(ctx).maybePop(),
                      ),
                      const SizedBox(height: 12),
                      if (last != null && last.approximate) _warn(state.t('lastSeen.approxWarn')),
                      if (!gpsOn) _warn(state.t('lastSeen.permOffWarn')),
                      if (last != null)
                        GlassCard(
                          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Kicker(state.t('lastSeen.kicker', args: <String, String>{'m': '${last.accuracyM}'})),
                              const SizedBox(height: 8),
                              InfoRow(label: state.t('lastSeen.lat'), value: last.lat.toStringAsFixed(5)),
                              const Sep(),
                              InfoRow(label: state.t('lastSeen.lng'), value: last.lng.toStringAsFixed(5)),
                              const Sep(),
                              InfoRow(label: state.t('lastSeen.accuracy'), value: '± ${last.accuracyM} m'),
                              const Sep(),
                              InfoRow(
                                label: state.t('lastSeen.recorded'),
                                value: '${L.clock(last.time)} ${L.dayPart(last.time, state.lang)}',
                              ),
                              const SizedBox(height: 8),
                              Text(
                                last.label,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: BS.ink),
                              ),
                            ],
                          ),
                        )
                      else if (state.locationUnavailable)
                        _stateCard(ctx, state.t('lastSeen.unavailableT'), state.t('lastSeen.unavailableB'))
                      else if (!gpsOn)
                        _stateCard(ctx, state.t('lastSeen.permOffT'), state.t('lastSeen.permOffB'))
                      else
                        _stateCard(ctx, state.t('lastSeen.noRecordT'), state.t('lastSeen.noRecordB')),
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
                                (item?.present ?? false)
                                    ? PillTag.ok(state.t('checklist.present'))
                                    : PillTag.alert(state.t('lastSeen.missing')),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (seenAt != null)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    L.clock(seenAt),
                                    style: const TextStyle(
                                      fontFamily: 'SonsieOne',
                                      fontSize: 30,
                                      color: BS.ink,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${L.dayPart(seenAt, state.lang)} · '
                                      '${L.dayWord(seenAt, state.lang, now: state.now)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: BS.kicker,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Text(
                                state.t('detail.neverSeen'),
                                style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.4),
                              ),
                            const SizedBox(height: 10),
                            const Sep(),
                            InfoRow(
                              label: state.t('detail.pocket'),
                              value: item == null ? '—' : state.t('pocket.${item.pocket}.place'),
                            ),
                            const Sep(),
                            InfoRow(
                              label: state.t('lastSeen.lastScanRow'),
                              value: scanAt == null ? '—' : L.clock(scanAt),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      NoteCard(title: state.t('lastSeen.limits'), body: state.t('lastSeen.limitsBody')),
                      const SizedBox(height: 12),
                      PillButton(
                        label: state.t('lastSeen.openMaps'),
                        onTap: last == null
                            ? null
                            : () async {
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
                        label: state.t('lastSeen.scanAgain'),
                        primary: false,
                        busy: state.inventoryBusy,
                        onTap: state.inventoryBusy ? null : () => _scanAgain(ctx),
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
