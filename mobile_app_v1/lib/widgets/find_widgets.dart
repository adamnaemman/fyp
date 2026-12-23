import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'common.dart';

/// Small white state card used on the Find screens (not connected, never
/// scanned, scanning, nothing detected...). One kicker + optional body.
class FindNotice extends StatelessWidget {
  const FindNotice({super.key, required this.title, this.body});

  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Kicker(title),
          if (body != null && body!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(body!, style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.5)),
          ],
        ],
      ),
    );
  }
}

/// Find home summary: how many items are missing (and their names) or
/// "All items detected", always with the shared last scan time. Reads the same
/// repository state as the Bag tab: missing list, last scan, connection,
/// scanning.
class FindSummaryCard extends StatelessWidget {
  const FindSummaryCard({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final bool scanning = state.findScanning;
    final bool hasScan = state.findHasScan;
    final DateTime? scanAt = state.findLastScan;
    final List<Item> missing = state.missingItems;
    final String headline;
    if (scanning) {
      headline = state.t('find.scanning');
    } else if (!hasScan) {
      headline = state.t('find.neverScannedT');
    } else if (missing.isNotEmpty) {
      headline = state.t('find.summaryMissing', args: <String, String>{'n': '${missing.length}'});
    } else {
      headline = state.t('find.summaryAllOk');
    }
    final String scanLine = scanAt == null
        ? state.t('find.summaryNoScan')
        : state.t('find.summaryLastScan', args: <String, String>{'time': L.clock(scanAt)});
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Kicker(state.t('find.summaryKicker')),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: Text(
                  headline,
                  style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: BS.ink, height: 1.25),
                ),
              ),
              if (!state.isConnected) ...<Widget>[
                const SizedBox(width: 8),
                Flexible(child: PillTag.grey(state.t('find.notConnected'))),
              ],
            ],
          ),
          if (hasScan && !scanning && missing.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              missing.map((Item i) => i.name).join(', '),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: BS.accent, height: 1.35),
            ),
          ],
          const SizedBox(height: 6),
          Text(scanLine, style: const TextStyle(fontSize: 11, color: BS.kicker)),
        ],
      ),
    );
  }
}

/// Signal pill shared by every Find screen: near / medium / far, or the
/// missing pill (a missing tag has no reading).
PillTag findLevelPill(AppState state, Item item) {
  if (!item.present) return PillTag.grey(state.t('find.missingPill'));
  final int? rssi = state.findRssi(item);
  final int level = SignalBars.levelFor(rssi);
  final String label = state.t(SignalBars.levelKey(rssi));
  switch (level) {
    case 4:
    case 3:
      return PillTag.ok(label);
    case 2:
      return PillTag.warn(label);
    case 1:
      return PillTag.alert(label);
    default:
      return PillTag.grey(label);
  }
}

/// One activity-log row (History + recent history on the item detail).
class FindLogRow extends StatelessWidget {
  const FindLogRow({super.key, required this.state, required this.entry});

  final AppState state;
  final LogEntry entry;

  @override
  Widget build(BuildContext context) {
    Color dotColor;
    String title;
    String subtitle;
    Widget? trailing;
    final String hm = L.clock(entry.time);

    switch (entry.type) {
      case LogType.scan:
        final bool complete = (entry.present ?? 0) >= (entry.total ?? 0);
        dotColor = complete ? BS.olive : BS.coralSoft;
        title = state.t(entry.zipOpen == true ? 'history.scanOpen' : 'history.scanClosed');
        if (!complete && entry.itemName != null) {
          subtitle = state.t('history.scanMissing', args: <String, String>{
            'time': hm,
            'name': entry.itemName ?? '',
            'pocket': state.t('pocket.${entry.pocket ?? 'A'}.place'),
          });
        } else {
          subtitle = state.t('history.scanCount', args: <String, String>{
            'time': hm,
            'a': '${entry.present ?? 0}',
            'b': '${entry.total ?? 0}',
          });
        }
        if (complete) {
          trailing = PillTag.ok(state.t('history.complete'));
        } else {
          final int missing = (entry.total ?? 0) - (entry.present ?? 0);
          trailing = PillTag.alert(state.t('history.missingN', args: <String, String>{'n': '$missing'}));
        }
        break;
      case LogType.missing:
        final LastSeenLocation? last = entry.itemName == null ? null : state.lastSeenFor(entry.itemName!);
        dotColor = const Color(0xFFF2A97A);
        title = state.t('history.lastLoc');
        subtitle = last == null
            ? (entry.itemName ?? '')
            : state.t('history.lastLocDetail', args: <String, String>{
                'name': entry.itemName ?? '',
                'place': last.shortPlace,
                'm': '${last.accuracyM}',
              });
        trailing = Text(hm, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: BS.ink2));
        break;
      case LogType.added:
        dotColor = const Color(0xFFE58AA0);
        title = state.t('history.tagRegistered');
        subtitle = '${entry.itemName ?? ''}${entry.note == null ? '' : ' · ${entry.note}'}';
        trailing = Text(hm, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: BS.ink2));
        break;
      case LogType.pocket:
        dotColor = BS.coralSoft;
        title = state.t('history.pocketChanged');
        subtitle = '${entry.itemName ?? ''} · ${entry.pocket == null ? '' : state.t('pocket.${entry.pocket}.place')}';
        trailing = Text(hm, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: BS.ink2));
        break;
      case LogType.removed:
        dotColor = BS.alert;
        title = state.t('history.removed');
        subtitle = entry.itemName ?? '';
        trailing = Text(hm, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: BS.ink2));
        break;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Dot(color: dotColor, size: 10),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: BS.ink)),
              const SizedBox(height: 1),
              Text(subtitle, style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.4)),
            ],
          ),
        ),
        ...<Widget>[
          const SizedBox(width: 8),
          trailing,
        ],
      ],
    );
  }
}
