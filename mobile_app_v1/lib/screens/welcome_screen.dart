import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// v5 screen "0b · Selamat datang" turned into a 3-page onboarding slider:
/// 1) How to use (3 steps)  2) AI & privacy  3) Permissions summary.
///
/// Swiping works, the 3 dots follow [PageController] via `onPageChanged`,
/// the main button is NEXT on pages 1-2 and GET STARTED on page 3, SKIP works
/// on every page. The onboarding itself is only shown on first launch
/// (`AppState.completeOnboarding` persists the flag).
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.state,
    required this.onStart,
    required this.onSkip,
  });

  final AppState state;
  final VoidCallback onStart;
  final VoidCallback onSkip;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  static const int _pageCount = 3;

  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page >= _pageCount - 1) {
      widget.onStart();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Widget _pageView(AppState s, String kicker, List<List<String>> steps) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      children: <Widget>[StepCard(kicker: kicker, steps: steps)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    final bool last = _page == _pageCount - 1;
    return BgScaffold(
      child: Stack(
        children: <Widget>[
          Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 0),
                child: Column(
                  children: <Widget>[
                    const Wordmark(fontSize: 42),
                    const SizedBox(height: 4),
                    Text(
                      s.t('kicker.smartbag'),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.4,
                        color: BS.kicker,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.t('tagline'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: BS.ink2),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: PageView(
                  key: const ValueKey('onboarding-pager'),
                  controller: _controller,
                  onPageChanged: (int i) => setState(() => _page = i),
                  children: <Widget>[
                    _pageView(s, s.t('welcome.how'), <List<String>>[
                      <String>[s.t('welcome.s1.t'), s.t('welcome.s1.s')],
                      <String>[s.t('welcome.s2.t'), s.t('welcome.s2.s')],
                      <String>[s.t('welcome.s3.t'), s.t('welcome.s3.s')],
                    ]),
                    _pageView(s, s.t('welcome.ai.kicker'), <List<String>>[
                      <String>[s.t('welcome.ai.s1.t'), s.t('welcome.ai.s1.s')],
                      <String>[s.t('welcome.ai.s2.t'), s.t('welcome.ai.s2.s')],
                      <String>[s.t('welcome.ai.s3.t'), s.t('welcome.ai.s3.s')],
                    ]),
                    _pageView(s, s.t('welcome.perm.kicker'), <List<String>>[
                      <String>[s.t('welcome.perm.s1.t'), s.t('welcome.perm.s1.s')],
                      <String>[s.t('welcome.perm.s2.t'), s.t('welcome.perm.s2.s')],
                    ]),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < _pageCount; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: 6),
                    Container(
                      key: ValueKey<String>('onboarding-dot-$i'),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _page ? BS.accent : BS.switchOff,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: <Widget>[
                    PillButton(
                      label: last ? s.t('welcome.start') : s.t('welcome.next'),
                      onTap: _next,
                    ),
                    const SizedBox(height: 12),
                    PillButton(label: s.t('welcome.skip'), primary: false, onTap: widget.onSkip),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ],
          ),
          const Sparkles(),
        ],
      ),
    );
  }
}
