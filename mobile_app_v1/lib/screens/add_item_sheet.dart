import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';

/// Bottom sheet for adding an item: name, category, pocket (and optional AI
/// auto-fill hint — the AI endpoint is configured at build time for M2).
class AddItemSheet extends StatefulWidget {
  const AddItemSheet({super.key, required this.state, this.listId});

  final AppState state;
  final String? listId;

  static Future<void> show(BuildContext context, AppState state, {String? listId}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext ctx) => AddItemSheet(state: state, listId: listId),
    );
  }

  @override
  State<AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<AddItemSheet> {
  final TextEditingController _name = TextEditingController();
  String _category = AppState.kCategories.first;
  String _pocket = 'A';
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = widget.state.t('add.needName'));
      return;
    }
    widget.state.addItem(
      name: _name.text,
      category: _category,
      pocket: _pocket,
      listId: widget.listId,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        margin: const EdgeInsets.all(10),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
        decoration: BoxDecoration(color: BS.bgTop, borderRadius: BorderRadius.circular(28)),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Kicker(s.t('add.kicker')),
                        Text(s.t('add.title'),
                            style: const TextStyle(fontFamily: 'SonsieOne', fontSize: 26, color: BS.ink)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: BS.ink2),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(s.t('add.name'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.ink2)),
              const SizedBox(height: 6),
              TextField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: BS.ink),
                decoration: InputDecoration(
                  hintText: s.t('add.nameHint'),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: BS.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: BS.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(color: BS.coral, width: 1.5),
                  ),
                ),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(_error!, style: const TextStyle(fontSize: 12, color: BS.alert)),
                ),
              const SizedBox(height: 14),
              Text(s.t('add.category'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.ink2)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final String c in AppState.kCategories)
                    _ChoiceChip(
                      label: s.t('cat.$c'),
                      selected: _category == c,
                      onTap: () => setState(() => _category = c),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(s.t('add.pocket'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.ink2)),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final String p in AppState.kPockets)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _ChoiceChip(
                        label: s.t('pocket.$p.place'),
                        selected: _pocket == p,
                        onTap: () => setState(() => _pocket = p),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              GlassCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                radius: 18,
                onTap: () {
                  showDialog<void>(
                    context: context,
                    builder: (BuildContext ctx) => AlertDialog(
                      title: Text(s.t('add.aiBtn'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      content: Text(s.t('add.aiNeeds'), style: const TextStyle(fontSize: 13.5, height: 1.4)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(s.t('cancel'), style: const TextStyle(color: BS.accent, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  );
                },
                child: Row(
                  children: [
                    const RoundIcon(icon: Icons.photo_camera_rounded, bg: BS.chip, fg: BS.kicker),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(s.t('add.aiBtn'),
                          style: const TextStyle(fontSize: 12.5, color: BS.ink2, fontWeight: FontWeight.w500)),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: BS.ink2),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: PillButton(
                      label: s.t('cancel'),
                      primary: false,
                      height: 46,
                      onTap: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 5,
                    child: PillButton(label: s.t('add.save'), height: 46, onTap: _save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFBE3D5) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? BS.coral : BS.line, width: selected ? 1.4 : 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? BS.accent : BS.ink2,
          ),
        ),
      ),
    );
  }
}
