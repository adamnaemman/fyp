import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'location_saved_screen.dart';

/// v5 screen "2c · Tukar lokasi": choose a new pocket for a tag.
class ChangeLocationScreen extends StatefulWidget {
  const ChangeLocationScreen({super.key, required this.state, required this.itemName, this.popOnSave = false});

  final AppState state;
  final String itemName;

  /// When true (Find → pocket map), saving just returns to the previous screen
  /// instead of pushing the "location saved" success screen.
  final bool popOnSave;

  @override
  State<ChangeLocationScreen> createState() => _ChangeLocationScreenState();
}

class _ChangeLocationScreenState extends State<ChangeLocationScreen> {
  late String _selected;

  @override
  void initState() {
    super.initState();
    final item = widget.state.itemByName(widget.itemName);
    _selected = item?.pocket ?? 'A';
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    final String oldPocket = s.itemByName(widget.itemName)?.pocket ?? _selected;
    return BgScaffold(
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: <Widget>[
              ScreenHeader(
                title: s.t('change.title'),
                subtitle: s.t('change.sub', args: <String, String>{'name': widget.itemName}),
                titleSize: 27,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 12),
              for (final String p in AppState.kPockets) ...<Widget>[
                _ChoiceCard(
                  letter: p,
                  title: s.t('pocket.$p.place'),
                  subtitle: s.t('change.$p.desc', args: <String, String>{
                    'n': '${s.itemsInPocket(p).length}',
                  }),
                  selected: _selected == p,
                  onTap: () => setState(() => _selected = p),
                ),
                const SizedBox(height: 12),
              ],
              NoteCard(
                title: s.t('change.noteTitle'),
                body: s.t('change.note', args: <String, String>{'name': widget.itemName}),
              ),
              const SizedBox(height: 12),
              PillButton(
                label: s.t('change.save'),
                onTap: () {
                  s.changePocket(widget.itemName, _selected);
                  if (widget.popOnSave) {
                    Navigator.of(context).pop();
                    return;
                  }
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => LocationSavedScreen(
                        state: s,
                        itemName: widget.itemName,
                        oldPocket: oldPocket,
                        newPocket: _selected,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const Sparkles(),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.letter,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String letter;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      color: selected ? const Color(0xF5FFF2EB) : BS.card,
      borderColor: selected ? BS.coralSoft : Colors.white,
      onTap: onTap,
      child: Row(
        children: <Widget>[
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? BS.coral : Colors.transparent,
              shape: BoxShape.circle,
              border: selected ? null : Border.all(color: const Color(0x99E8502F), width: 1.2),
            ),
            child: selected
                ? const Icon(Icons.check_rounded, size: 14, color: BS.textOnPrimary)
                : null,
          ),
          const SizedBox(width: 12),
          GlyphBadge(
            letter,
            size: 34,
            bg: selected ? BS.coralSoft : BS.peach,
            fg: selected ? BS.textOnPrimary : BS.ink,
            fontSize: 14.28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.ink)),
                const SizedBox(height: 1),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: BS.kicker)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
