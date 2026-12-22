import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'item_saved_screen.dart';
import 'loading_screen.dart';

/// v5 screen "5g · Semakan banyak": AI found several items in one photo;
/// adjust quantity or remove rows before saving.
class BulkReviewScreen extends StatefulWidget {
  const BulkReviewScreen({super.key, required this.state, this.listId});

  final AppState state;
  final String? listId;

  @override
  State<BulkReviewScreen> createState() => _BulkReviewScreenState();
}

class _BulkReviewScreenState extends State<BulkReviewScreen> {
  late List<ItemDraft> _items;

  @override
  void initState() {
    super.initState();
    _items = <ItemDraft>[
      ItemDraft(name: 'Power bank', category: 'Elektronik', pocket: 'A', qty: 1),
      ItemDraft(name: 'Kabel USB-C', category: 'Elektronik', pocket: 'A', qty: 2),
      ItemDraft(name: 'Botol air', category: 'Lain-lain', pocket: 'B', qty: 1),
      ItemDraft(name: 'Buku nota', category: 'Buku', pocket: 'C', qty: 1),
    ];
  }

  String _abbr(String name) {
    final String n = name.trim();
    if (n.length < 2) return n.toUpperCase();
    return n.substring(0, 2).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    final int distinct = _items.length;
    return BgScaffold(
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: <Widget>[
              ScreenHeader(
                title: s.t('bulk.title', args: <String, String>{'n': '$distinct'}),
                subtitle: s.t('ai.itemsFound', args: <String, String>{'n': '$distinct'}),
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Kicker(s.t('bulk.found', args: <String, String>{'n': '$distinct'})),
                    const SizedBox(height: 4),
                    for (int i = 0; i < _items.length; i++) ...<Widget>[
                      if (i > 0) const Sep(),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7EDE6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                _abbr(_items[i].name),
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: BS.kicker),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    _items[i].name,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.ink),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    s.t('cat.${_items[i].category}'),
                                    style: const TextStyle(fontSize: 11, color: BS.ink2),
                                  ),
                                ],
                              ),
                            ),
                            _QtyButton(
                              label: '−',
                              onTap: () {
                                setState(() {
                                  if (_items[i].qty > 1) {
                                    _items[i].qty--;
                                  } else {
                                    _items.removeAt(i);
                                  }
                                });
                              },
                            ),
                            SizedBox(
                              width: 24,
                              child: Text(
                                '${_items[i].qty}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: BS.ink),
                              ),
                            ),
                            _QtyButton(
                              label: '+',
                              onTap: () => setState(() => _items[i].qty++),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              NoteCard(
                title: s.t('bulk.noteTitle'),
                body: s.t('bulk.note', args: <String, String>{'n': '$distinct'}),
              ),
              const SizedBox(height: 16),
              PillButton(
                label: s.t('bulk.save', args: <String, String>{'n': '$distinct'}),
                onTap: _items.isEmpty
                    ? null
                    : () {
                        final String first = _items.first.name;
                        s.addDrafts(List<ItemDraft>.from(_items), listId: widget.listId);
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(builder: (_) => ItemSavedScreen(state: s, itemName: first)),
                        );
                      },
              ),
              const SizedBox(height: 12),
              PillButton(
                label: s.t('bulk.rescan'),
                primary: false,
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(builder: (_) => LoadingScreen(state: s)),
                ),
              ),
            ],
          ),
          const Sparkles(),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFFDF6F0),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: BS.line, width: 1),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.accent, height: 1.1),
        ),
      ),
    );
  }
}
