import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'register_tag_screen.dart';

/// v5 screen "5d · Tag asing": an EPC that is not in the catalogue.
class ForeignTagScreen extends StatelessWidget {
  const ForeignTagScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return BgScaffold(
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: <Widget>[
              ScreenHeader(
                title: state.t('foreign.title'),
                subtitle: state.t('foreign.sub', args: <String, String>{'n': '1'}),
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                borderColor: const Color(0x66F27267),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const GlyphBadge('?', size: 38, bg: BS.coralSoft, fg: BS.textOnPrimary, fontSize: 15.12),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                state.t('foreign.unknown'),
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.ink),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.foreignEpc,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.6,
                                  color: BS.kicker,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Sep(),
                    const SizedBox(height: 8),
                    Text(
                      state.t('foreign.info', args: <String, String>{
                        'n': '${state.foreignReads}',
                        'r': '${state.foreignRssi}',
                        'time': L.clock(state.foreignSeen),
                      }),
                      style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Text(
                  state.t('foreign.note'),
                  style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.5),
                ),
              ),
              const SizedBox(height: 16),
              PillButton(
                label: state.t('foreign.register'),
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => RegisterTagScreen(state: state, epc: state.foreignEpc),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              PillButton(
                label: state.t('foreign.ignore'),
                primary: false,
                onTap: () {
                  state.dismissForeignTag();
                  Navigator.of(context).maybePop();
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
