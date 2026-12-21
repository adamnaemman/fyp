import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../config.dart';
import '../services/ai_autofill_service.dart';
import '../state/app_state.dart';
import '../theme.dart';

/// Bottom sheet for adding an item: name, category, pocket. The "AI isi
/// auto" card takes a photo (camera or gallery), sends it to the Apps Script
/// proxy and fills the name + category (M2); the user can edit before saving.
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
  bool _aiBusy = false;
  String? _aiError;
  List<String> _aiCandidates = <String>[];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _chooseAiSource() async {
    if (_aiBusy) return;
    if (!AppConfig.aiConfigured) {
      if (!mounted) return;
      final AppState s = widget.state;
      await showDialog<void>(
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
      return;
    }
    final AppState s = widget.state;
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: BS.bgTop,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.t('add.aiPickTitle'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: BS.ink)),
              const SizedBox(height: 8),
              ListTile(
                leading: const RoundIcon(icon: Icons.photo_camera_rounded),
                title: Text(s.t('add.aiCamera'), style: const TextStyle(fontSize: 14, color: BS.ink)),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const RoundIcon(icon: Icons.photo_library_rounded),
                title: Text(s.t('add.aiGallery'), style: const TextStyle(fontSize: 14, color: BS.ink)),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null) return;
    await _runAi(source);
  }

  Future<void> _runAi(ImageSource source) async {
    setState(() {
      _aiBusy = true;
      _aiError = null;
    });
    try {
      final XFile? picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (picked == null) {
        if (mounted) setState(() => _aiBusy = false);
        return;
      }
      final Uint8List bytes = await picked.readAsBytes();
      final String mime = (picked.mimeType ?? 'image/jpeg').startsWith('image/')
          ? (picked.mimeType ?? 'image/jpeg')
          : 'image/jpeg';
      final AiSuggestion sug = await AiAutofillService().suggestFromImage(bytes, mime: mime);
      if (!mounted) return;
      setState(() {
        _name.text = sug.name;
        _category = sug.category;
        _aiCandidates = sug.candidates;
        _aiBusy = false;
        _aiError = null;
        _error = null;
      });
    } on AiAutofillException catch (e) {
      if (mounted) {
        setState(() {
          _aiBusy = false;
          _aiError = e.message;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _aiBusy = false;
          _aiError = e.toString();
        });
      }
    }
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
                onTap: _aiBusy ? null : _chooseAiSource,
                child: Row(
                  children: [
                    const RoundIcon(icon: Icons.photo_camera_rounded, bg: BS.chip, fg: BS.kicker),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(_aiBusy ? s.t('add.aiBusy') : s.t('add.aiBtn'),
                          style: const TextStyle(fontSize: 12.5, color: BS.ink2, fontWeight: FontWeight.w500)),
                    ),
                    if (_aiBusy)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: BS.accent),
                      )
                    else
                      const Icon(Icons.chevron_right_rounded, color: BS.ink2),
                  ],
                ),
              ),
              if (_aiCandidates.length > 1) ...[
                const SizedBox(height: 10),
                Text(s.t('add.aiCandidates'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: BS.ink2)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final String c in _aiCandidates)
                      _ChoiceChip(
                        label: c,
                        selected: _name.text.trim() == c,
                        onTap: () => setState(() => _name.text = c),
                      ),
                  ],
                ),
              ],
              if (_aiError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('${s.t('add.aiError')} (${_aiError!})',
                      style: const TextStyle(fontSize: 12, color: BS.alert)),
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
