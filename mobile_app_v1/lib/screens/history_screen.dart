import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/find_widgets.dart';
import '../widgets/nav_bar.dart';
import 'find_item_detail_screen.dart';

/// Find → History: read-only activity log (scan · GPS · tags) with filters and
/// CSV export. Tap a row to open that item's detail screen.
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
          bottom: BottomNav(state: s, active: 2),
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
            _LogEntryRow(state: state, entry: entries[i]),
          ],
        ],
      ),
    );
  }
}

/// One log row: tapping it opens the item detail when the entry belongs to a
/// catalogue item. The log itself stays read-only.
class _LogEntryRow extends StatelessWidget {
  const _LogEntryRow({required this.state, required this.entry});

  final AppState state;
  final LogEntry entry;

  @override
  Widget build(BuildContext context) {
    final String? name = entry.itemName;
    final bool tappable = name != null && state.itemByName(name) != null;
    final Widget row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(child: FindLogRow(state: state, entry: entry)),
          if (tappable) ...<Widget>[
            const SizedBox(width: 4),
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Icon(Icons.chevron_right_rounded, size: 18, color: BS.inkMuted),
            ),
          ],
        ],
      ),
    );
    if (!tappable) return row;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => FindItemDetailScreen(state: state, itemName: name)),
      ),
      child: row,
    );
  }
}
