import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';
import 'item_saved_screen.dart';

/// v5 screen "5f · Borang barang": editable item form (name, description,
/// category, size, colour) reached from 5b "+ TAMBAH BARANG" or 5e "EDIT".
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, required this.state, this.draft, this.listId});

  final AppState state;
  final ItemDraft? draft;
  final String? listId;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late String _category;
  late String _size;
  late int _colorIndex;

  static const List<String> _topCats = <String>['Elektronik', 'Dokumen', 'Buku'];

  @override
  void initState() {
    super.initState();
    final ItemDraft? d = widget.draft;
    _name = TextEditingController(text: d?.name ?? '');
    _desc = TextEditingController(text: d?.description ?? '');
    _category = d?.category ?? 'Elektronik';
    _size = 'Sederhana';
    _colorIndex = 0;
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _save() {
    final AppState s = widget.state;
    final String name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('add.needName'))));
      return;
    }
    s.addItem(
      name: name,
      category: _category,
      pocket: widget.draft?.pocket ?? 'A',
      listId: widget.listId,
      description: _desc.text.trim().isEmpty ? null : _desc.text.trim(),
      size: _size,
      color: '#${AppState.kColors[_colorIndex].toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}',
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => ItemSavedScreen(state: s, itemName: name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    final List<String> cats = <String>[..._topCats];
    if (!cats.contains(_category)) cats.add(_category);
    return BgScaffold(
      bottom: BottomNav(state: s, active: 1),
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: <Widget>[
              ScreenHeader(
                title: s.t('form.title'),
                subtitle: s.t('form.sub'),
                titleSize: 27,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    height: 140,
                    width: double.infinity,
                    child: widget.draft?.imageBytes != null
                        ? Image.memory(widget.draft!.imageBytes!, fit: BoxFit.cover)
                        : Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: <Color>[Color(0xFFF8F0E7), Color(0xFFF1E3D5)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xDDFFFFFF), width: 1),
                            ),
                            child: Text(
                              s.t('ai.photo', args: <String, String>{'n': '1024'}),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                                color: BS.kicker,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Kicker(s.t('form.details')),
                    const SizedBox(height: 8),
                    BsField(controller: _name, hint: s.t('form.nameHint')),
                    const SizedBox(height: 8),
                    BsField(controller: _desc, hint: s.t('form.descHint')),
                    const SizedBox(height: 10),
                    Kicker(s.t('ai.category')),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final String c in cats)
                          SelChip(
                            L.categoryLabel(c, s.lang),
                            selected: _category == c,
                            onTap: () => setState(() => _category = c),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Kicker(s.t('form.size')),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final String sz in AppState.kSizes)
                          SelChip(
                            s.t('size.$sz'),
                            selected: _size == sz,
                            onTap: () => setState(() => _size = sz),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Kicker(s.t('form.color')),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        for (int i = 0; i < AppState.kColors.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => setState(() => _colorIndex = i),
                              child: Container(
                                width: 28,
                                height: 28,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Color(AppState.kColors[i]),
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                    color: i == _colorIndex ? Colors.white : Color(AppState.kColors[i]),
                                    width: 1,
                                  ),
                                ),
                                child: i == _colorIndex
                                    ? const Icon(Icons.check_rounded, size: 14, color: BS.textOnPrimary)
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              PillButton(label: s.t('form.save'), onTap: _save),
              const SizedBox(height: 12),
              PillButton(label: s.t('form.cancel'), primary: false, height: 42, onTap: () => Navigator.of(context).maybePop()),
            ],
          ),
          const Sparkles(),
        ],
      ),
    );
  }
}
