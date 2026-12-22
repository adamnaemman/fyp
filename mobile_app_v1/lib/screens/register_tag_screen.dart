import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'foreign_tag_screen.dart';
import 'item_saved_screen.dart';

/// v5 screen "5c · Daftar tag": register a scanned EPC as an item.
class RegisterTagScreen extends StatefulWidget {
  const RegisterTagScreen({super.key, required this.state, this.epc, this.startTime});

  final AppState state;
  final String? epc;
  final DateTime? startTime;

  @override
  State<RegisterTagScreen> createState() => _RegisterTagScreenState();
}

class _RegisterTagScreenState extends State<RegisterTagScreen> {
  final TextEditingController _name = TextEditingController();
  String _category = 'Elektronik';
  String _pocket = 'A';

  String get _epc => widget.epc ?? 'E2806A96 0000 8027 FFFF 0005';

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    const List<String> topCats = <String>['Elektronik', 'Buku', 'Dokumen', 'Lain-lain'];
    return BgScaffold(
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: <Widget>[
              ScreenHeader(
                title: s.t('reg.title'),
                subtitle: s.t('reg.sub'),
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF2EB),
                        shape: BoxShape.circle,
                        border: Border.all(color: BS.coralSoft, width: 1),
                      ),
                      child: Text(
                        s.t('reg.badge'),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: BS.accent),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            s.t('reg.detected'),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.ink),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _epc,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.6,
                              color: BS.kicker,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.t('reg.scanned', args: <String, String>{
                              'time': L.clock(widget.startTime ?? s.now),
                              'r': '-52',
                            }),
                            style: const TextStyle(fontSize: 11, color: BS.ink2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Kicker(s.t('reg.details')),
                    const SizedBox(height: 8),
                    Text(s.t('reg.name'), style: const TextStyle(fontSize: 12, color: BS.ink2)),
                    const SizedBox(height: 6),
                    BsField(controller: _name, hint: s.t('form.nameHint')),
                    const SizedBox(height: 10),
                    Text(s.t('reg.category'), style: const TextStyle(fontSize: 12, color: BS.ink2)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final String c in topCats)
                          SelChip(
                            c == 'Lain-lain' ? s.t('cat.Lain') : L.categoryLabel(c, s.lang),
                            selected: _category == c,
                            onTap: () => setState(() => _category = c),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(s.t('reg.pocket'), style: const TextStyle(fontSize: 12, color: BS.ink2)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final String p in AppState.kPockets)
                          SelChip(
                            s.t('pocket.$p.short'),
                            selected: _pocket == p,
                            onTap: () => setState(() => _pocket = p),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.t('reg.note', args: <String, String>{
                        'list': s.listShortTitle(s.dailyList),
                      }),
                      style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              PillButton(
                label: s.t('reg.save'),
                onTap: () {
                  final String name = _name.text.trim().isEmpty ? s.t('reg.detected') : _name.text.trim();
                  s.addItem(
                    name: name,
                    category: _category,
                    pocket: _pocket,
                    epc: _epc,
                    listId: 'daily',
                  );
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(builder: (_) => ItemSavedScreen(state: s, itemName: name)),
                  );
                },
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => ForeignTagScreen(state: s)),
                  ),
                  child: Text(
                    s.t('reg.foreignLink'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.ink2),
                  ),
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
