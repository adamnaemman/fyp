import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/find_widgets.dart';
import '../widgets/nav_bar.dart';
import 'change_location_screen.dart';
import 'last_seen_screen.dart';

/// Find → one shared item detail screen. Opened by tapping any item on the Find
/// screens (Find in bag, Pocket map, Last location list, History).
///
/// Shows the item's shared status (same latest scan as the Bag tab): status,
/// signal, pocket, last location and recent history. Actions follow the
/// status: a missing item has no "move pocket" action.
class FindItemDetailScreen extends StatelessWidget {
  const FindItemDetailScreen({super.key, required this.state, required this.itemName});

  final AppState state;
  final String itemName;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        final Item? item = state.itemByName(itemName);
        if (item == null) {
          return BgScaffold(
            bottom: BottomNav(state: state, active: 2),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ScreenHeader(
                    title: state.t('detail.title'),
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
          );
        }
        final int? rssi = state.findRssi(item);
        final DateTime? seenAt = item.lastSeen;
        final LastSeenLocation? last = state.lastSeenFor(item.name);
        final List<LogEntry> recent =
            state.log.where((LogEntry e) => e.itemName == item.name).take(5).toList(growable: false);
        return BgScaffold(
          bottom: BottomNav(state: state, active: 2),
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: <Widget>[
                  ScreenHeader(
                    title: state.t('detail.title'),
                    subtitle: state.t('detail.sub', args: <String, String>{
                      'name': item.name,
                      'short': L.epcShort(item.epc),
                    }),
                    titleSize: 27,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 12),
                  // ---- status + signal + pocket (same source as the Bag tab)
                  GlassCard(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                item.name,
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: BS.ink),
                              ),
                            ),
                            item.present
                                ? PillTag.ok(state.t('checklist.present'))
                                : PillTag.alert(state.t('checklist.missing')),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.epc,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.0,
                            color: BS.kicker,
                          ),
                        ),
                        if (!item.present) ...<Widget>[
                          const SizedBox(height: 6),
                          Text(
                            state.t('detail.missingBody'),
                            style: const TextStyle(fontSize: 12, color: BS.alert, height: 1.4),
                          ),
                        ],
                        const SizedBox(height: 10),
                        const Sep(),
                        const SizedBox(height: 10),
                        Kicker(state.t('detail.signalKicker')),
                        const SizedBox(height: 6),
                        if (rssi != null) ...<Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: <Widget>[
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    '$rssi dBm',
                                    style: const TextStyle(
                                      fontFamily: 'SonsieOne',
                                      fontSize: 28,
                                      color: BS.ink,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              findLevelPill(state, item),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SignalBars(rssi: rssi, barWidth: 20, gap: 5),
                          const SizedBox(height: 8),
                          Text(
                            state.t('detail.signalRough'),
                            style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.5),
                          ),
                        ] else ...<Widget>[
                          Text(
                            '—',
                            style: const TextStyle(
                              fontFamily: 'SonsieOne',
                              fontSize: 28,
                              color: BS.inkMuted,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            state.t('detail.noSignal'),
                            style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.4),
                          ),
                        ],
                        const SizedBox(height: 10),
                        const Sep(),
                        const SizedBox(height: 10),
                        Kicker(state.t('detail.pocketKicker')),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            GlyphBadge(
                              item.pocket,
                              size: 36,
                              bg: BS.coralSoft,
                              fg: BS.textOnPrimary,
                              fontSize: 15.12,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    state.t('pocket.${item.pocket}.place'),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.ink),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    seenAt == null
                                        ? state.t('detail.neverSeen')
                                        : state.t('detail.lastSeen', args: <String, String>{
                                            'time':
                                                '${L.clock(seenAt)} · ${L.dayWord(seenAt, state.lang, now: state.now)}',
                                          }),
                                    style: const TextStyle(fontSize: 11, color: BS.kicker),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // ---- last location (saved coordinates + accuracy)
                  GlassCard(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                    onTap: last == null
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => LastSeenScreen(state: state, itemName: item.name),
                              ),
                            ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(child: Kicker(state.t('detail.lastLocKicker'))),
                            if (last != null && last.approximate) ...<Widget>[
                              const SizedBox(width: 8),
                              PillTag.warn(state.t('lastSeen.approxWarn')),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (last == null)
                          Text(
                            state.t('detail.noLocation'),
                            style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.4),
                          )
                        else ...<Widget>[
                          Text(
                            last.label,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: BS.ink),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${last.lat.toStringAsFixed(5)}, ${last.lng.toStringAsFixed(5)} · ± ${last.accuracyM} m',
                            style: const TextStyle(fontSize: 12, color: BS.kicker),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            state.t('lastSeen.recorded', args: <String, String>{
                              'time': '${L.clock(last.time)} ${L.dayPart(last.time, state.lang)}',
                            }),
                            style: const TextStyle(fontSize: 11, color: BS.ink2),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // ---- recent history (read-only log rows for this item)
                  GlassCard(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Kicker(state.t('detail.historyKicker', args: <String, String>{'n': '${recent.length}'})),
                        const SizedBox(height: 6),
                        if (recent.isEmpty)
                          Text(
                            state.t('detail.noHistory'),
                            style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.4),
                          )
                        else
                          for (int i = 0; i < recent.length; i++) ...<Widget>[
                            if (i > 0) const Sep(margin: EdgeInsets.symmetric(vertical: 4)),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: FindLogRow(state: state, entry: recent[i]),
                            ),
                          ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // ---- actions that fit the status
                  if (item.present) ...<Widget>[
                    PillButton(
                      label: state.t('detail.movePocket'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ChangeLocationScreen(state: state, itemName: item.name, popOnSave: true),
                        ),
                      ),
                    ),
                    if (last != null) const SizedBox(height: 10),
                  ],
                  if (last != null || !item.present)
                    PillButton(
                      label: state.t('detail.openLocation'),
                      primary: !item.present,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LastSeenScreen(state: state, itemName: item.name),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
              ),
              const Sparkles(),
            ],
          ),
        );
      },
    );
  }
}
