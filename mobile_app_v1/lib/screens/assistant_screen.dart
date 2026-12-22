import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/inventory_round.dart';
import '../models/item.dart';
import '../services/assistant_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class _ChatItem {
  _ChatItem({
    required this.fromUser,
    required this.text,
    this.cardKind,
    this.cardItem,
    this.cardList,
    this.pending,
    this.suggestions = const <String>[],
  });

  final bool fromUser;
  final String text;
  final String? cardKind;
  final String? cardItem;
  final String? cardList;
  final AssistantAction? pending;
  final List<String> suggestions;
  bool resolved = false;
}

/// "BagSense Assistant" — ONE assistant opened from the Beg tab.
/// BM/EN (replies in the user's language), answers only from the phone data,
/// shows a confirmation card before any write, never deletes.
class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key, required this.state, this.service});

  final AppState state;
  final AssistantService? service;

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  late final AssistantService _svc;
  final List<_ChatItem> _messages = <_ChatItem>[];
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _typing = false;
  bool _noticeSeen = false;

  @override
  void initState() {
    super.initState();
    _svc = widget.service ?? AssistantService(state: widget.state);
    _noticeSeen = widget.state.assistantNoticeSeen;
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send(String raw) async {
    final String text = raw.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_ChatItem(fromUser: true, text: text));
      _typing = true;
      _input.clear();
    });
    _scrollToEnd();
    final AssistantReply reply = await _svc.send(text);
    if (!mounted) return;
    setState(() {
      _typing = false;
      _messages.add(_ChatItem(
        fromUser: false,
        text: reply.text,
        cardKind: reply.cardKind,
        cardItem: reply.cardItem,
        cardList: reply.cardList,
        pending: reply.pending,
        suggestions: reply.suggestions,
      ));
    });
    _scrollToEnd();
  }

  void _confirm(int index) {
    final _ChatItem m = _messages[index];
    final AssistantAction? a = m.pending;
    if (a == null || m.resolved) return;
    a.apply(widget.state);
    final AppState s = widget.state;
    String done;
    if (a.type == 'movePocket') {
      done = s.t('assistant.doneMove', args: <String, String>{
        'name': a.itemName,
        'pocket': a.pocket ?? '',
      });
    } else {
      final PackingList? l = s.listById(a.listId ?? '');
      done = s.t('assistant.doneAdd', args: <String, String>{
        'name': a.itemName,
        'list': l == null ? (a.listId ?? '') : s.listShortTitle(l),
      });
    }
    setState(() {
      m.resolved = true;
      _messages.add(_ChatItem(fromUser: false, text: done));
    });
    _scrollToEnd();
  }

  void _cancel(int index) {
    final _ChatItem m = _messages[index];
    if (m.resolved) return;
    setState(() {
      m.resolved = true;
      _messages.add(_ChatItem(fromUser: false, text: widget.state.t('assistant.cancelled')));
    });
    _scrollToEnd();
  }

  /// Context-aware suggestion chips: when items are missing the first chip is
  /// "Where is [first missing item]?"; otherwise the general questions.
  List<String> _suggestedChips(AppState s) {
    final List<Item> missing = s.missingItems;
    final List<String> raw = <String>[
      if (missing.isNotEmpty)
        s.t('assistant.whereIs', args: <String, String>{'name': missing.first.name})
      else
        s.t('assistant.q1'),
      s.t('assistant.q1'),
      s.t('assistant.q2'),
      s.t('assistant.q3'),
      s.t('assistant.q4'),
    ];
    final List<String> out = <String>[];
    for (final String q in raw) {
      if (q.isNotEmpty && !out.contains(q)) out.add(q);
    }
    return out.take(4).toList(growable: false);
  }

  // ------------------------------------------------------------- cards
  Widget _card(_ChatItem m) {
    final AppState s = widget.state;
    switch (m.cardKind) {
      case 'missing':
        final List<Item> missing = s.missingItems;
        if (missing.isEmpty) return const SizedBox.shrink();
        return _DataCard(
          title: s.t('assistant.cardMissing'),
          rows: <Widget>[
            for (final Item i in missing)
              _DataRow(
                dot: BS.alert,
                title: i.name,
                trailing: s.t('pocket.${i.pocket}.short'),
              ),
          ],
        );
      case 'location':
        final String name = m.cardItem ?? '';
        final LastSeenLocation? cp = s.lastSeenFor(name);
        if (cp == null) {
          return _DataCard(
            title: s.t('assistant.cardLocation'),
            rows: <Widget>[
              _DataRow(
                dot: BS.inkMuted,
                title: name,
                subtitle: s.locationUnavailable ? s.t('lastSeen.unavailableT') : s.t('lastSeen.noneYet'),
              ),
            ],
          );
        }
        return _DataCard(
          title: s.t('assistant.cardLocation'),
          rows: <Widget>[
            _DataRow(dot: BS.accent, title: name, subtitle: cp.label),
            _DataRow(
              dot: BS.inkMuted,
              title: '${L.clock(cp.time)} ${L.dayPart(cp.time, s.lang)}',
              trailing: '±${cp.accuracyM} m',
            ),
            if (cp.approximate)
              _DataRow(dot: BS.kicker, title: s.t('lastSeen.approxWarn')),
          ],
        );
      case 'item':
        final Item? it = s.itemByName(m.cardItem ?? '');
        if (it == null) return const SizedBox.shrink();
        return _DataCard(
          title: s.t('assistant.cardItem'),
          rows: <Widget>[
            _DataRow(
              dot: it.present ? BS.olive : BS.alert,
              title: it.name,
              subtitle: s.t('pocket.${it.pocket}.place'),
              trailing: it.present ? s.t('checklist.present') : s.t('checklist.missing'),
            ),
            if (it.lastRssi != null)
              _DataRow(dot: BS.inkMuted, title: '${it.lastRssi} dBm', subtitle: s.t('find.rssiNote')),
          ],
        );
      case 'list':
        final PackingList? l = s.listById(m.cardList ?? '');
        if (l == null) return const SizedBox.shrink();
        final List<Item> items = s.itemsOfList(l);
        return _DataCard(
          title: s.t('assistant.cardList'),
          rows: <Widget>[
            for (final Item i in items)
              _DataRow(
                dot: i.present ? BS.olive : BS.alert,
                title: i.name,
                trailing: s.t('pocket.${i.pocket}.short'),
                subtitle: i.present ? null : s.t('checklist.missing'),
              ),
          ],
        );
      case 'pocket':
        final String pocket = m.cardItem ?? 'A';
        final List<Item> inPocket = s.itemsInPocket(pocket);
        if (inPocket.isEmpty) return const SizedBox.shrink();
        return _DataCard(
          title: s.t('assistant.cardPocket', args: <String, String>{'p': pocket}),
          rows: <Widget>[
            for (final Item i in inPocket)
              _DataRow(
                dot: i.present ? BS.olive : BS.alert,
                title: i.name,
                subtitle: s.t('pocket.$pocket.place'),
                trailing: i.present ? s.t('checklist.present') : s.t('checklist.missing'),
              ),
          ],
        );
      case 'scans':
        final List<InventoryRound> rounds = s.rounds.take(3).toList(growable: false);
        if (rounds.isEmpty) {
          return _DataCard(title: s.t('assistant.cardScans'), rows: <Widget>[
            _DataRow(dot: BS.inkMuted, title: s.t('assistant.recentNone')),
          ]);
        }
        return _DataCard(
          title: s.t('assistant.cardScans'),
          rows: <Widget>[
            for (final InventoryRound r in rounds)
              _DataRow(
                dot: r.missingItems.isEmpty ? BS.olive : BS.alert,
                title: '${L.clock(r.timestamp)} · ${r.presentCount} of ${r.totalCount}',
                subtitle: r.missingItems.isEmpty
                    ? s.t('checklist.noMissing')
                    : r.missingItems.map((Item i) => i.name).join(', '),
              ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _bubble(int index) {
    final _ChatItem m = _messages[index];
    final AppState s = widget.state;
    final bool cardHasContent = m.cardKind != null &&
        !(m.cardKind == 'missing' && s.missingItems.isEmpty) &&
        !(m.cardKind == 'pocket' && s.itemsInPocket(m.cardItem ?? '').isEmpty) &&
        !(m.cardKind == 'list' && m.cardList == null);
    final Widget body = Column(
      crossAxisAlignment: m.fromUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          constraints: const BoxConstraints(maxWidth: 310),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: BoxDecoration(
            color: m.fromUser ? BS.coral : BS.card,
            borderRadius: BorderRadius.circular(16),
            border: m.fromUser ? null : Border.all(color: BS.line, width: 1),
          ),
          child: Text(
            m.text,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: m.fromUser ? BS.textOnPrimary : BS.ink,
            ),
          ),
        ),
        if (cardHasContent) ...<Widget>[
          const SizedBox(height: 6),
          _card(m),
        ],
        if (!m.fromUser && m.suggestions.isNotEmpty) ...<Widget>[
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final String q in m.suggestions)
                SelChip(
                  q,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  onTap: _typing ? null : () => _send(q),
                ),
            ],
          ),
        ],
        if (m.pending != null && !m.resolved) ...<Widget>[
          const SizedBox(height: 6),
          _ConfirmCard(
            state: s,
            onConfirm: () => _confirm(index),
            onCancel: () => _cancel(index),
          ),
        ],
        if (m.pending != null && m.resolved && m.text.isNotEmpty)
          const SizedBox.shrink(),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
        child: body,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    final List<String> chips = _suggestedChips(s);
    return BgScaffold(
      child: Column(
        children: <Widget>[
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              itemCount: 1 + (_noticeSeen ? 0 : 1) + _messages.length + (_typing ? 1 : 0),
              itemBuilder: (BuildContext context, int raw) {
                int i = raw;
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ScreenHeader(
                      title: s.t('assistant.title'),
                      subtitle: s.t('assistant.sub'),
                      titleSize: 27,
                      onBack: () => Navigator.of(context).maybePop(),
                    ),
                  );
                }
                i -= 1;
                if (!_noticeSeen) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                const Icon(Icons.info_outline_rounded, size: 18, color: BS.kicker),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    s.t('assistant.notice'),
                                    style: const TextStyle(fontSize: 12, color: BS.ink, height: 1.4),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  widget.state.dismissAssistantNotice();
                                  setState(() => _noticeSeen = true);
                                },
                                child: Text(
                                  s.t('assistant.noticeOk'),
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: BS.accent),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  i -= 1;
                }
                if (i < _messages.length) return _bubble(i);
                // typing indicator
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      s.t('assistant.typing'),
                      style: const TextStyle(fontSize: 12, color: BS.ink2, fontStyle: FontStyle.italic),
                    ),
                  ),
                );
              },
            ),
          ),
          // Suggested question chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: <Widget>[
                for (final String c in chips)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: SelChip(
                      c,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      onTap: _typing ? null : () => _send(c),
                    ),
                  ),
              ],
            ),
          ),
          // Input row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 10, 10),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: BsField(
                    controller: _input,
                    hint: s.t('assistant.inputHint'),
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                const SizedBox(width: 6),
                Material(
                  color: BS.accent,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _typing ? null : () => _send(_input.text),
                    child: const SizedBox(
                      width: 46,
                      height: 46,
                      child: Icon(Icons.send_rounded, color: BS.textOnPrimary, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DataCard extends StatelessWidget {
  const _DataCard({required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 330),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: BS.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BS.line, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: 0.8, color: BS.ink2),
          ),
          const SizedBox(height: 6),
          ...rows,
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({required this.dot, required this.title, this.subtitle, this.trailing});

  final Color dot;
  final String title;
  final String? subtitle;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Dot(color: dot, size: 8),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: BS.ink)),
                if (subtitle != null)
                  Text(subtitle!, style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.35)),
              ],
            ),
          ),
          if (trailing != null)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(trailing!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: BS.kicker)),
            ),
        ],
      ),
    );
  }
}

class _ConfirmCard extends StatelessWidget {
  const _ConfirmCard({required this.state, required this.onConfirm, required this.onCancel});

  final AppState state;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 330),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: BoxDecoration(
        color: BS.warnTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextButton(
            onPressed: onCancel,
            child: Text(
              state.t('assistant.cancel'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: BS.ink2),
            ),
          ),
          const SizedBox(width: 4),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: BS.accent,
              foregroundColor: BS.textOnPrimary,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onPressed: onConfirm,
            child: Text(
              state.t('assistant.confirm'),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
