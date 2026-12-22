import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/ai_autofill_service.dart';
import '../services/permission_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/nav_bar.dart';
import '../widgets/permission_gate.dart';
import 'ai_review_screen.dart';
import 'item_form_screen.dart';

/// The ONE "Add item" entry: camera, gallery or manual.
///
/// * Camera / Gallery: pick a photo (resized to max 1024 px, JPEG 80) →
///   AI Review → pocket & tag (Item form) → saved.
/// * Manual: straight to the Item form (always works, no camera, no AI).
/// Camera permission is asked only when the camera is tapped; denied →
/// explanation with TRY AGAIN / OPEN SETTINGS, while gallery and manual keep
/// working.
class AddItemChooser extends StatelessWidget {
  const AddItemChooser({
    super.key,
    required this.state,
    this.listId,
    this.aiService,
    this.pickImage,
  });

  final AppState state;
  final String? listId;
  final AiAutofillService? aiService;

  /// Test hook: replaces the platform image picker.
  final Future<Uint8List?> Function(BuildContext context, ImageSource source)? pickImage;

  Future<Uint8List?> _pick(BuildContext context, ImageSource source) async {
    if (pickImage != null) return pickImage!(context, source);
    try {
      final XFile? f = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (f == null) return null;
      return await f.readAsBytes();
    } catch (_) {
      return null;
    }
  }

  Future<void> _photo(BuildContext context, ImageSource source) async {
    if (source == ImageSource.camera) {
      final bool ok = await ensurePermission(context, state, AppPerm.camera);
      if (!ok || !context.mounted) return;
    }
    final Uint8List? bytes = await _pick(context, source);
    if (!context.mounted || bytes == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AiReviewScreen(
          state: state,
          listId: listId,
          initialImage: bytes,
          aiService: aiService,
        ),
      ),
    );
  }

  void _manual(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ItemFormScreen(
          state: state,
          listId: listId,
          draft: ItemDraft(name: '', epc: state.repo.nextDemoEpc()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BgScaffold(
      bottom: BottomNav(state: state, active: 0),
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: <Widget>[
              ScreenHeader(
                title: state.t('add.title'),
                subtitle: state.t('add.sub'),
                titleSize: 27,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 12),
              _Option(
                icon: Icons.photo_camera_rounded,
                title: state.t('add.camera'),
                subtitle: state.t('add.cameraSub'),
                onTap: () => _photo(context, ImageSource.camera),
              ),
              const SizedBox(height: 10),
              _Option(
                icon: Icons.photo_library_rounded,
                title: state.t('add.gallery'),
                subtitle: state.t('add.gallerySub'),
                onTap: () => _photo(context, ImageSource.gallery),
              ),
              const SizedBox(height: 10),
              _Option(
                icon: Icons.edit_note_rounded,
                title: state.t('add.manual'),
                subtitle: state.t('add.manualSub'),
                onTap: () => _manual(context),
              ),
            ],
          ),
          const Sparkles(),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          RoundIcon(icon: icon, bg: BS.peach, fg: BS.kicker, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: BS.ink),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: BS.ink2)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: BS.inkMuted),
        ],
      ),
    );
  }
}
