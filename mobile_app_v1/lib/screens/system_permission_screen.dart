import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// v5 screen "0c · Izin sistem": replica of the Android location dialog so the
/// flow can be demonstrated; the real Android prompt is still requested by the
/// OS when the app is built with location permission.
class SystemPermissionScreen extends StatefulWidget {
  const SystemPermissionScreen({
    super.key,
    required this.state,
    required this.onDone,
    this.onBack,
  });

  final AppState state;
  final VoidCallback onDone;
  final VoidCallback? onBack;

  @override
  State<SystemPermissionScreen> createState() => _SystemPermissionScreenState();
}

class _SystemPermissionScreenState extends State<SystemPermissionScreen> {
  String _precision = 'precise';

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    return BgScaffold(
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
            children: <Widget>[
              ScreenHeader(
                title: s.t('sys.title'),
                subtitle: s.t('sys.sub'),
                titleSize: 27,
                onBack: widget.onBack ?? () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    GlyphBadge('GPS', size: 56, bg: BS.peach, fg: BS.ink, fontSize: 13),
                    const SizedBox(height: 8),
                    Text(
                      s.t('sys.q'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.ink, height: 1.45),
                    ),
                    const SizedBox(height: 8),
                    Text(s.t('sys.body'), style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.5)),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        SelChip(
                          s.t('sys.precise'),
                          selected: _precision == 'precise',
                          onTap: () => setState(() => _precision = 'precise'),
                        ),
                        const SizedBox(width: 6),
                        SelChip(
                          s.t('sys.approx'),
                          selected: _precision == 'approx',
                          onTap: () => setState(() => _precision = 'approx'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    PillButton(
                      label: s.t('sys.whileUsing'),
                      height: 44,
                      fontSize: 12,
                      onTap: () {
                        s.setGpsGranted(true);
                        widget.onDone();
                      },
                    ),
                    const SizedBox(height: 8),
                    PillButton(
                      label: s.t('sys.onlyThis'),
                      primary: false,
                      height: 42,
                      fontSize: 12,
                      onTap: () {
                        s.setGpsGranted(true);
                        widget.onDone();
                      },
                    ),
                    const SizedBox(height: 8),
                    PillButton(
                      label: s.t('sys.deny'),
                      primary: false,
                      height: 42,
                      fontSize: 12,
                      onTap: () {
                        s.setGpsGranted(false);
                        widget.onDone();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              NoteCard(title: s.t('sys.noteTitle'), body: s.t('sys.noteBody')),
            ],
          ),
          const Sparkles(),
        ],
      ),
    );
  }
}
