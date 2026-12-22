import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/confirm_remove.dart';
import 'change_location_screen.dart';
import 'history_screen.dart';
import 'item_form_screen.dart';
import 'last_seen_screen.dart';

/// v5 screen "2b · Butiran tag".
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key, required this.state, required this.itemName});

  final AppState state;
  final String itemName;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late String _name;

  AppState get state => widget.state;

  @override
  void initState() {
    super.initState();
    _name = widget.itemName;
  }

  /// Opens the edit form and follows a rename (the form pops with the new name).
  Future<void> _edit(Item item) async {
    final String? renamed = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => ItemFormScreen(state: state, editItem: item)),
    );
    if (renamed != null && renamed.isNotEmpty && mounted) {
      setState(() => _name = renamed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext ctx, _) {
        final Item? item = state.itemByName(_name);
        if (item == null) {
          return const BgScaffold(child: SizedBox.shrink());
        }
        final List<PocketMove> history = state.pocketHistoryFor(item.name);
        final DateTime? latest = history.isNotEmpty ? history.first.time : item.lastSeen;
        final LastSeenLocation? last = state.lastSeenFor(item.name);
        final DateTime registered = item.registeredAt ?? DateTime(2026, 12, 2);
        return BgScaffold(
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: <Widget>[
                  ScreenHeader(
                    title: state.t('item.title'),
                    subtitle: state.t('item.sub', args: <String, String>{
                      'name': item.name,
                      'short': L.epcShort(item.epc),
                    }),
                    onBack: () => Navigator.of(ctx).maybePop(),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    onTap: () => Navigator.of(ctx).push(
                      MaterialPageRoute<void>(builder: (_) => ChangeLocationScreen(state: state, itemName: item.name)),
                    ),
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
                        const SizedBox(height: 6),
                        Text(
                          item.epc,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.0,
                            color: BS.kicker,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Sep(),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                state.t('item.kind'),
                                style: const TextStyle(fontSize: 12, color: BS.ink2),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                state.t('item.registered', args: <String, String>{
                                  'date': L.dayMonthYear(registered, state.lang),
                                }),
                                textAlign: TextAlign.end,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: BS.kicker),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    onTap: () {
                      if (last == null) return;
                      Navigator.of(ctx).push(
                        MaterialPageRoute<void>(builder: (_) => LastSeenScreen(state: state, itemName: item.name)),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Kicker(state.t('item.locInBag')),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            GlyphBadge(item.pocket, size: 40, bg: BS.coralSoft, fg: BS.textOnPrimary, fontSize: 16.8),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    state.t('pocket.${item.pocket}.place'),
                                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: BS.ink),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    _savedLine(latest),
                                    style: const TextStyle(fontSize: 12, color: BS.kicker),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.t('item.locNote'),
                          style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                    onTap: () => Navigator.of(ctx).push(
                      MaterialPageRoute<void>(builder: (_) => HistoryScreen(state: state)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Kicker(state.t('item.historyN', args: <String, String>{'n': '${history.length}'})),
                        const SizedBox(height: 6),
                        for (int i = 0; i < history.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: <Widget>[
                                Dot(
                                  color: BS.ring,
                                  size: 9,
                                  outline: i > 0,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    state.t('pocket.${history[i].pocket}.place'),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: i == 0 ? FontWeight.w600 : FontWeight.w500,
                                      color: BS.ink,
                                    ),
                                  ),
                                ),
                                Text(
                                  _historyTime(history[i].time),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: i == 0 ? BS.accent : BS.kicker,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  PillButton(
                    label: state.t('form.edit'),
                    onTap: () => _edit(item),
                  ),
                  const SizedBox(height: 10),
                  PillButton(
                    label: state.t('item.change'),
                    primary: false,
                    onTap: () => Navigator.of(ctx).push(
                      MaterialPageRoute<void>(builder: (_) => ChangeLocationScreen(state: state, itemName: item.name)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: TextButton(
                      onPressed: () async {
                        final bool ok = await confirmRemoveItem(ctx, state, item.name);
                        if (!ok || !ctx.mounted) return;
                        state.removeItem(item.name);
                        Navigator.of(ctx).maybePop();
                      },
                      child: Text(
                        state.t('item.remove'),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.ink2, letterSpacing: 0.6),
                      ),
                    ),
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

  String _savedLine(DateTime? t) {
    if (t == null) return '';
    final DateTime now = state.now;
    final bool today = t.year == now.year && t.month == now.month && t.day == now.day;
    if (today) {
      return state.t('item.savedToday', args: <String, String>{'time': L.clock(t)});
    }
    return state.t('item.savedOn', args: <String, String>{'date': L.dayMonth(t, state.lang)});
  }

  String _historyTime(DateTime t) {
    final DateTime now = state.now;
    final bool today = t.year == now.year && t.month == now.month && t.day == now.day;
    if (today) return state.t('item.historyToday', args: <String, String>{'time': L.clock(t)});
    return '${L.dayMonth(t, state.lang)} · ${L.clock(t)}';
  }
}
