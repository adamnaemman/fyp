import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';

/// v5 screen "2e · Sejarah": scan log · GPS · tags with filter chips and CSV
/// export.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.state});

  final AppState state;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'all';

  bool _matches(LogEntry e) {
    switch (_filter) {
      case 'scan':
        return e.type == LogType.scan;
      case 'location':
        return e.type == LogType.missing || e.type == LogType.pocket;
      case 'tag':
        return e.type == LogType.added || e.type == LogType.removed;
      default:
        return true;
    }
  }

  String _csv(List<LogEntry> log) {
    final StringBuffer b = StringBuffer('time,type,item,present,total,pocket\n');
    for (final LogEntry e in log) {
      b.writeln(
        '${e.time.toIso8601String()},${e.type.name},${e.itemName ?? ''},${e.present ?? ''},${e.total ?? ''},${e.pocket ?? ''}',
      );
    }
    return b.toString();
  }

  String _dayKey(DateTime t) => '${t.year}-${t.month}-${t.day}';

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    return ListenableBuilder(
      listenable: s,
      builder: (BuildContext context, _) {
        final DateTime now = s.now;
        final DateTime today = DateTime(now.year, now.month, now.day);
        final DateTime yesterday = today.subtract(const Duration(days: 1));
        final List<LogEntry> log = s.log.where(_matches).toList();
        final List<DateTime> days = <DateTime>[];
        for (final LogEntry e in log) {
          final DateTime d = DateTime(e.time.year, e.time.month, e.time.day);
          if (!days.contains(d)) days.add(d);
        }
        return BgScaffold(
          bottom: BottomNav(state: s, active: 3),
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: <Widget>[
                  ScreenHeader(
                    title: s.t('history.title'),
                    subtitle: s.t('history.sub'),
                    titleSize: 34,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      SelChip(s.t('history.all'), selected: _filter == 'all', onTap: () => setState(() => _filter = 'all')),
                      SelChip(s.t('history.scan'), selected: _filter == 'scan', onTap: () => setState(() => _filter = 'scan')),
                      SelChip(s.t('history.location'), selected: _filter == 'location', onTap: () => setState(() => _filter = 'location')),
                      SelChip(s.t('history.tag'), selected: _filter == 'tag', onTap: () => setState(() => _filter = 'tag')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (log.isEmpty)
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Text(s.t('settings.historyEmpty'), style: const TextStyle(fontSize: 12.5, color: BS.ink2)),
                    ),
                  for (final DateTime d in days) ...<Widget>[
                    _DayCard(state: s, day: d, today: today, yesterday: yesterday, entries: log.where((LogEntry e) => _dayKey(e.time) == _dayKey(d)).toList()),
                    const SizedBox(height: 12),
                  ],
                  PillButton(
                    label: s.t('history.export'),
                    primary: false,
                    height: 48,
                    fontSize: 14,
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: _csv(log)));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(s.t('history.exported'))),
                      );
                    },
                  ),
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

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.state,
    required this.day,
    required this.today,
    required this.yesterday,
    required this.entries,
  });

  final AppState state;
  final DateTime day;
  final DateTime today;
  final DateTime yesterday;
  final List<LogEntry> entries;

  @override
  Widget build(BuildContext context) {
    String header;
    if (day == today) {
      header = state.t('history.todayHeader', args: <String, String>{'date': L.dayMonthUpper(day, state.lang)});
    } else if (day == yesterday) {
      header = state.t('history.yesterdayHeader', args: <String, String>{'date': L.dayMonthUpper(day, state.lang)});
    } else {
      header = L.dayMonthUpper(day, state.lang);
    }
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Kicker(header),
          const SizedBox(height: 6),
          for (int i = 0; i < entries.length; i++) ...<Widget>[
            if (i > 0) const Sep(margin: EdgeInsets.symmetric(vertical: 4)),
            _LogRow(state: state, entry: entries[i]),
          ],
        ],
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({required this.state, required this.entry});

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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          Dot(color: dotColor, size: 10),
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
      ),
    );
  }
}
