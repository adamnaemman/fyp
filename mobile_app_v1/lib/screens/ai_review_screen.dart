import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n.dart';
import '../services/ai_autofill_service.dart';
import '../services/permission_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';
import '../widgets/permission_gate.dart';
import 'bulk_review_screen.dart';
import 'item_form_screen.dart';

/// v5 screen "5e · Semakan AI": photo + up to 3 name suggestions + one
/// category (of the 6 allowed categories) from the AI, then the "pocket & tag"
/// step (Item form) → item saved.
///
/// When opened from the Add-item chooser it receives [initialImage] and runs
/// the AI right away. Without a photo it shows the FigCraft sample suggestion
/// (demo). Failure states: camera denied (checked before pick), offline,
/// timeout, bad JSON/empty name, low confidence — each shows a clear note and
/// the manual form (Edit / Item form) always works.
class AiReviewScreen extends StatefulWidget {
  const AiReviewScreen({
    super.key,
    required this.state,
    this.listId,
    this.initialImage,
    this.aiService,
  });

  final AppState state;
  final String? listId;
  final Uint8List? initialImage;
  final AiAutofillService? aiService;

  @override
  State<AiReviewScreen> createState() => _AiReviewScreenState();
}

class _AiReviewScreenState extends State<AiReviewScreen> {
  Uint8List? _imageBytes;
  List<String> _candidates = <String>['Power bank', 'Charger', 'Adaptor'];
  String _name = 'Power bank';
  String _category = 'Elektronik';
  bool _busy = false;
  bool _lowConfidence = false;
  String? _error;

  /// True once a real AI suggestion replaced the demo sample.
  bool _real = false;

  @override
  void initState() {
    super.initState();
    _imageBytes = widget.initialImage;
    if (_imageBytes != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _runAi(_imageBytes!));
    }
  }

  String _errorText(String code) {
    final AppState s = widget.state;
    if (code == 'timeout') return s.t('ai.timeout');
    if (code == 'network') return s.t('ai.offline');
    if (code == 'bad_json' || code == 'empty_name' || code.startsWith('redirect')) {
      return s.t('ai.badResponse');
    }
    return '${s.t('ai.error')} ($code)';
  }

  Future<void> _runAi(Uint8List bytes) async {
    final AppState s = widget.state;
    setState(() {
      _busy = true;
      _error = null;
      _lowConfidence = false;
    });
    try {
      final AiSuggestion sug =
          await (widget.aiService ?? AiAutofillService()).suggestFromImage(bytes, mime: 'image/jpeg');
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
        _candidates = sug.candidates.take(3).toList(growable: false);
        _name = sug.name;
        _category = sug.category;
        _lowConfidence = sug.lowConfidence;
        _real = true;
        _busy = false;
      });
    } on AiAutofillException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = _errorText(e.message);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = s.t('ai.error');
        });
      }
    }
  }

  Future<void> _repick(ImageSource source) async {
    if (source == ImageSource.camera) {
      final bool ok = await ensurePermission(context, widget.state, AppPerm.camera);
      if (!ok || !mounted) return;
    }
    try {
      final XFile? picked = await ImagePicker().pickImage(source: source, maxWidth: 1024, imageQuality: 80);
      if (picked == null) return;
      final Uint8List bytes = await picked.readAsBytes();
      if (!mounted) return;
      await _runAi(bytes);
    } catch (_) {
      if (mounted) setState(() => _error = widget.state.t('add.pickFailed'));
    }
  }

  void _accept() {
    final AppState s = widget.state;
    if (_name.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.t('ai.needName'))));
      return;
    }
    // Pocket & tag step (5f) — saving there leads to "Item saved" (5h).
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ItemFormScreen(
          state: s,
          listId: widget.listId,
          draft: ItemDraft(
            name: _name.trim(),
            category: _category,
            imageBytes: _imageBytes,
            epc: s.repo.nextDemoEpc(),
          ),
        ),
      ),
    );
  }

  void _edit() {
    final AppState s = widget.state;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ItemFormScreen(
          state: s,
          listId: widget.listId,
          draft: ItemDraft(
            name: _name.trim(),
            category: _category,
            imageBytes: _imageBytes,
            epc: s.repo.nextDemoEpc(),
          ),
        ),
      ),
    );
  }

  /// Demo path (no photo): the sample "many items" photo review.
  void _openBulk() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BulkReviewScreen(state: widget.state, listId: widget.listId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    return BgScaffold(
      bottom: BottomNav(state: s, active: 0),
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: <Widget>[
              ScreenHeader(
                title: s.t('ai.title'),
                subtitle: s.t('ai.sub'),
                titleSize: 27,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.all(12),
                onTap: _imageBytes == null && !_real ? _openBulk : null,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    height: 170,
                    width: double.infinity,
                    child: _imageBytes != null
                        ? Image.memory(_imageBytes!, fit: BoxFit.cover)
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
              if (_busy) ...<Widget>[
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: BS.coral),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(s.t('ai.busy'), style: const TextStyle(fontSize: 12, color: BS.ink2)),
                    ),
                  ],
                ),
              ],
              if (_error != null) ...<Widget>[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  decoration: BoxDecoration(color: BS.alertTint, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(Icons.error_outline_rounded, size: 18, color: BS.alert),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(fontSize: 12, color: BS.ink, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_lowConfidence) ...<Widget>[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  decoration: BoxDecoration(color: BS.warnTint, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Icon(Icons.warning_amber_rounded, size: 18, color: BS.kicker),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.t('ai.lowConfidence'),
                          style: const TextStyle(fontSize: 12, color: BS.ink, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Kicker(s.t('ai.names', args: <String, String>{'n': '${_candidates.length}'})),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final String c in _candidates)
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
                        for (final String cat in AppState.kCategories)
                          SelChip(
                            L.categoryLabel(cat, s.lang),
                            selected: _category == cat,
                            onTap: () => setState(() => _category = cat),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.t('ai.catNote'),
                      style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              NoteCard(title: s.t('ai.noteTitle'), body: s.t('ai.note')),
              const SizedBox(height: 16),
              PillButton(label: s.t('ai.accept'), onTap: _busy ? null : _accept),
              const SizedBox(height: 10),
              PillButton(label: s.t('ai.edit'), primary: false, height: 44, onTap: _busy ? null : _edit),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: PillButton(
                      label: s.t(_imageBytes == null ? 'ai.takePhoto' : 'ai.retake'),
                      primary: false,
                      height: 44,
                      fontSize: 12,
                      onTap: _busy ? null : () => _repick(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PillButton(
                      label: s.t('ai.gallery'),
                      primary: false,
                      height: 44,
                      fontSize: 12,
                      onTap: _busy ? null : () => _repick(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Sparkles(),
        ],
      ),
    );
  }
}
