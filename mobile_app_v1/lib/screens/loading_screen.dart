import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import 'foreign_tag_screen.dart';
import 'missing_screen.dart';

/// v5 screen "6 · Loading": "Mengimbas beg…" card while the bag answers the
/// inventory round. After the round:
/// * foreign tag seen  → 5d Foreign tag (register or ignore)
/// * missing items     → 3 Missing item (handles several)
/// * all present       → back to the Beg tab (its checklist is already updated)
/// * no answer (6 s)   → timeout state with TRY AGAIN / CLOSE
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key, required this.state});

  final AppState state;

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  bool _done = false;
  bool _timeout = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    final AppState s = widget.state;
    if (!mounted) return;
    setState(() => _timeout = false);
    if (!s.isConnected) {
      Navigator.of(context).maybePop();
      return;
    }
    final int before = s.rounds.length;
    await s.requestScan();
    if (!mounted) return;
    final bool gotRound = s.rounds.length > before;
    if (!gotRound) {
      setState(() => _timeout = true);
      return;
    }
    _afterRound();
  }

  void _afterRound() {
    final AppState s = widget.state;
    if (!mounted || _done) return;
    _done = true;
    final NavigatorState nav = Navigator.of(context);
    if (s.hasForeignTag) {
      nav.pushReplacement(MaterialPageRoute<void>(builder: (_) => ForeignTagScreen(state: s)));
    } else if (s.missingItems.isNotEmpty) {
      nav.pushReplacement(MaterialPageRoute<void>(builder: (_) => MissingScreen(state: s)));
    } else {
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    if (_timeout) {
      return BgScaffold(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  s.t('beg.timeoutTitle'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: BS.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  s.t('beg.timeoutBody'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: BS.ink2, height: 1.5),
                ),
                const SizedBox(height: 18),
                PillButton(
                  label: s.t('perm.tryAgain'),
                  onTap: () {
                    _done = false;
                    _run();
                  },
                ),
                const SizedBox(height: 10),
                PillButton(
                  label: s.t('perm.close'),
                  primary: false,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return BgScaffold(
      child: Center(
        child: Container(
          width: 200,
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 26),
          decoration: BoxDecoration(
            color: BS.card,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white, width: 1),
            boxShadow: const <BoxShadow>[
              BoxShadow(color: BS.shadowWarm, blurRadius: 18, offset: Offset(0, 6)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: const <BoxShadow>[
                    BoxShadow(color: Color(0x40E8502F), blurRadius: 10, offset: Offset(0, 4)),
                  ],
                ),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Color(0xCCE8502F),
                    backgroundColor: Color(0x1AE8502F),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                s.t('loading.scanning'),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: BS.ink2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
