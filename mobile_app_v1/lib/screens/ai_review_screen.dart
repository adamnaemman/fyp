import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../config.dart';
import '../l10n.dart';
import '../services/ai_autofill_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';
import 'bulk_review_screen.dart';
import 'item_form_screen.dart';
import 'item_saved_screen.dart';

/// v5 screen "5e · Semakan AI": photo + AI name suggestions + category chips.
/// Starts with the design's sample suggestion (Power bank / Charger / Adaptor)
/// so the screen matches FigCraft; the camera button replaces it with a real
/// photo → DeepSeek auto-fill (M2) result.
class AiReviewScreen extends StatefulWidget {
  const AiReviewScreen({super.key, required this.state, this.listId});

  final AppState state;
  final String? listId;

  @override
  State<AiReviewScreen> createState() => _AiReviewScreenState();
}

class _AiReviewScreenState extends State<AiReviewScreen> {
  Uint8List? _imageBytes;
  List<String> _candidates = <String>['Power bank', 'Charger', 'Adaptor'];
  String _name = 'Power bank';
  String _category = 'Elektronik';
  bool _busy = false;
  String? _error;
  bool _real = false;

  static const List<String> _topCats = <String>['Elektronik', 'Dokumen', 'Buku'];

  Future<void> _pickPhoto() async {
    if (_busy) return;
    final AppState s = widget.state;
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: BS.bgTop,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(s.t('ai.pickTitle'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: BS.ink)),
              const SizedBox(height: 8),
              ListTile(
                leading: const RoundIcon(icon: Icons.photo_camera_rounded, bg: BS.chip, fg: BS.kicker),
                title: Text(s.t('ai.camera'), style: const TextStyle(fontSize: 14, color: BS.ink)),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const RoundIcon(icon: Icons.photo_library_rounded, bg: BS.chip, fg: BS.kicker),
                title: Text(s.t('ai.pickGallery'), style: const TextStyle(fontSize: 14, color: BS.ink)),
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
    if (!AppConfig.aiConfigured) {
      if (mounted) setState(() => _error = widget.state.t('add.aiNeeds'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final XFile? picked = await ImagePicker().pickImage(source: source, maxWidth: 1024, imageQuality: 80);
      if (picked == null) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      final Uint8List bytes = await picked.readAsBytes();
      final String mime = (picked.mimeType ?? 'image/jpeg').startsWith('image/')
          ? (picked.mimeType ?? 'image/jpeg')
          : 'image/jpeg';
      final AiSuggestion sug = await AiAutofillService().suggestFromImage(bytes, mime: mime);
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
        _candidates = sug.candidates;
        _name = sug.name;
        _category = sug.category;
        _busy = false;
        _error = null;
        _real = true;
      });
    } on AiAutofillException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = '${widget.state.t('ai.error')} (${e.message})';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = widget.state.t('ai.error');
        });
      }
    }
  }

  /// Demo path when no photo is available: sample "many items" photo review.
  Future<void> _openBulk() async {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BulkReviewScreen(state: widget.state, listId: widget.listId)),
    );
  }

  void _accept() {
    final AppState s = widget.state;
    s.addItem(
      name: _name,
      category: _category,
      pocket: 'A',
      listId: widget.listId,
      description: _real ? null : 'Bank kuasa 10,000 mAh · putih',
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => ItemSavedScreen(state: s, itemName: _name)),
    );
  }

  void _edit() {
    final ItemDraft d = ItemDraft(
      name: _name,
      category: _category,
      pocket: 'A',
      imageBytes: _imageBytes,
      description: _real ? '' : 'Bank kuasa 10,000 mAh · putih',
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ItemFormScreen(state: widget.state, draft: d, listId: widget.listId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    final List<String> cands = _candidates.isEmpty ? <String>[_name] : _candidates;
    return Stack(
      children: <Widget>[
        BgScaffold(
          bottom: BottomNav(state: s, active: 1),
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: <Widget>[
                  ScreenHeader(
                    title: s.t('ai.title'),
                    subtitle: s.t('ai.sub'),
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.all(12),
                    onTap: _openBulk,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        height: 140,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            if (_imageBytes != null)
                              Image.memory(_imageBytes!, fit: BoxFit.cover)
                            else
                              Container(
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
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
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
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Material(
                                color: const Color(0xF2FFFDF8),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: _busy ? null : _pickPhoto,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: _busy
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(strokeWidth: 2, color: BS.coral),
                                          )
                                        : const Icon(Icons.photo_camera_rounded, size: 18, color: BS.accent),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_busy) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(s.t('ai.busy'), style: const TextStyle(fontSize: 12, color: BS.ink2)),
                  ],
                  if (_error != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(fontSize: 12, color: BS.alert)),
                  ],
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Kicker(s.t('ai.names', args: <String, String>{'n': '${cands.length}'})),
                        const SizedBox(height: 6),
                        Text(_name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: BS.ink)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            for (final String c in cands)
                              SelChip(c, selected: _name == c, onTap: () => setState(() => _name = c)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Kicker(s.t('ai.category')),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: <Widget>[
                            for (final String c in _topCats)
                              SelChip(
                                L.categoryLabel(c, s.lang),
                                selected: _category == c,
                                onTap: () => setState(() => _category = c),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(s.t('ai.catNote'), style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.5)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  NoteCard(title: s.t('ai.noteTitle'), body: s.t('ai.note')),
                  const SizedBox(height: 16),
                  PillButton(label: s.t('ai.accept'), onTap: _accept),
                  const SizedBox(height: 12),
                  PillButton(label: s.t('ai.edit'), primary: false, onTap: _edit),
                ],
              ),
              const Sparkles(),
            ],
          ),
        ),
      ],
    );
  }
}
