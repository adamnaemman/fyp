import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';
import 'item_saved_screen.dart';

/// v5 screen "5f · Borang barang": the "pocket & tag" step of the single
/// Add-item flow (and the edit form).
///
/// * New item: name, description, category (6 categories), size, colour,
///   pocket (A/B/C) and the tag EPC (pre-filled with the next free demo EPC).
/// * Edit mode: same form pre-filled from [editItem]; saving calls updateItem.
/// * A duplicate EPC is rejected with the name of the item that owns it.
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({
    super.key,
    required this.state,
    this.draft,
    this.listId,
    this.editItem,
  });

  final AppState state;
  final ItemDraft? draft;
  final String? listId;
  final Item? editItem;

  bool get isEdit => editItem != null;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late final TextEditingController _epc;
  late String _category;
  late String _size;
  late int _colorIndex;
  late String _pocket;
  String? _epcError;

  @override
  void initState() {
    super.initState();
    final ItemDraft? d = widget.draft;
    final Item? e = widget.editItem;
    _name = TextEditingController(text: e?.name ?? d?.name ?? '');
    _desc = TextEditingController(text: e?.description ?? d?.description ?? '');
    _epc = TextEditingController(text: e?.epc ?? d?.epc ?? widget.state.repo.nextDemoEpc());
    _category = e?.category ?? d?.category ?? 'Elektronik';
    _size = e?.size ?? 'Sederhana';
    _pocket = e?.pocket ?? d?.pocket ?? 'A';
    _colorIndex = 0;
    final String? hex = e?.color;
    if (hex != null) {
      final int? v = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
      if (v != null) {
        final int i = AppState.kColors.indexWhere((int c) => (c & 0xFFFFFF) == (v & 0xFFFFFF));
        if (i >= 0) _colorIndex = i;
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _epc.dispose();
    super.dispose();
  }

  static String _norm(String s) => s.toUpperCase().replaceAll(RegExp(r'\s+'), '');

  String? _duplicateOwner(String epc) {
    final String wanted = _norm(epc);
    if (wanted.isEmpty || epc == '—') return null;
    final String? self = widget.editItem?.name;
    for (final Item i in widget.state.items) {
      if (i.name == self) continue;
      if (_norm(i.epc) == wanted) return i.name;
    }
    return null;
  }

  void _save() {
    final AppState s = widget.state;
    final String name = _name.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('add.needName'))));
      return;
    }
    final String epc = _epc.text.trim();
    final String? owner = _duplicateOwner(epc);
    if (owner != null) {
      setState(() => _epcError = s.t('form.epcDup', args: <String, String>{'name': owner}));
      return;
    }
    setState(() => _epcError = null);
    final String colorHex = '#${AppState.kColors[_colorIndex].toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
    final String? desc = _desc.text.trim().isEmpty ? null : _desc.text.trim();

    if (widget.isEdit) {
      final bool ok = s.updateItem(
        widget.editItem!.name,
        name: name,
        category: _category,
        pocket: _pocket,
        description: desc ?? widget.editItem!.description,
        size: _size,
        color: colorHex,
        epc: epc.isEmpty ? null : epc,
      );
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('form.updated'))));
        // Pop with the (possibly new) name so the detail screen can follow a rename.
        Navigator.of(context).pop(name);
      }
      return;
    }

    s.addItem(
      name: name,
      category: _category,
      pocket: _pocket,
      listId: widget.listId,
      description: desc,
      size: _size,
      color: colorHex,
      epc: epc.isEmpty ? null : epc,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => ItemSavedScreen(state: s, itemName: name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    final List<String> cats = <String>[...AppState.kCategories];
    if (!cats.contains(_category)) cats.add(_category);
    return BgScaffold(
      bottom: BottomNav(state: s, active: 0),
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: <Widget>[
              ScreenHeader(
                title: s.t(widget.isEdit ? 'form.titleEdit' : 'form.title'),
                subtitle: s.t(widget.isEdit ? 'form.subEdit' : 'form.sub'),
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
                    Kicker(s.t('form.pocket')),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final String p in AppState.kPockets)
                          SelChip(
                            s.t('pocket.$p.place'),
                            selected: _pocket == p,
                            onTap: () => setState(() => _pocket = p),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Kicker(s.t('form.epc')),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(child: BsField(controller: _epc, hint: s.t('form.epcHint'))),
                        const SizedBox(width: 6),
                        TextButton(
                          onPressed: () => setState(() {
                            _epc.text = s.repo.nextDemoEpc();
                            _epcError = null;
                          }),
                          child: Text(
                            s.t('form.epcAuto'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.accent),
                          ),
                        ),
                      ],
                    ),
                    if (_epcError != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        _epcError!,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.alert),
                      ),
                    ],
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
                                width: 32,
                                height: 32,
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
              PillButton(
                label: s.t('form.cancel'),
                primary: false,
                height: 42,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
          const Sparkles(),
        ],
      ),
    );
  }
}
