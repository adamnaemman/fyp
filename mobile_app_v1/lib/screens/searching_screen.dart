import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';

/// v5 screen "1b · Mencari beg": scanning state while connecting to the bag.
/// Auto-returns to the Connect tab (now connected, screen 4) when paired.
class SearchingScreen extends StatefulWidget {
  const SearchingScreen({super.key, required this.state});

  final AppState state;

  @override
  State<SearchingScreen> createState() => _SearchingScreenState();
}

class _SearchingScreenState extends State<SearchingScreen> {
  bool _wasConnected = false;

  @override
  void initState() {
    super.initState();
    _wasConnected = widget.state.isConnected;
    widget.state.addListener(_onState);
    if (!_wasConnected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  @override
  void dispose() {
    widget.state.removeListener(_onState);
    super.dispose();
  }

  Future<void> _start() async {
    await widget.state.connectBag();
    _leaveIfConnected();
  }

  void _onState() {
    _leaveIfConnected();
  }

  void _leaveIfConnected() {
    if (!mounted) return;
    if (!_wasConnected && widget.state.isConnected) {
      _wasConnected = true;
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    return ListenableBuilder(
      listenable: s,
      builder: (BuildContext context, _) {
        return BgScaffold(
          bottom: BottomNav(state: s, active: 0),
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: <Widget>[
                  ScreenHeader(
                    title: s.t('searching.title'),
                    subtitle: s.t('searching.sub'),
                    titleSize: 27,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Column(
                      children: <Widget>[
                        Container(
                          width: 96,
                          height: 96,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xCCE8502F), width: 1.6),
                          ),
                          child: const SizedBox(
                            width: 34,
                            height: 34,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: BS.coral,
                              backgroundColor: Color(0x33E8502F),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          s.t('searching.body', args: <String, String>{
                            'name': s.nearbyDevices.isEmpty ? 'BagSense-68CC' : 'BagSense-68CC',
                          }),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.ink),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.t('searching.sub2'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, color: BS.ink2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  NoteCard(
                    title: s.t('searching.notFound'),
                    body: <String>[
                      s.t('searching.tip1'),
                      s.t('searching.tip2'),
                      s.t('searching.tip3'),
                    ].join('\n'),
                  ),
                  const SizedBox(height: 16),
                  PillButton(
                    label: s.t('searching.retry'),
                    busy: s.isSearching,
                    onTap: s.isSearching ? null : _start,
                  ),
                  const SizedBox(height: 12),
                  PillButton(
                    label: s.t('searching.cancel'),
                    primary: false,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
              const Sparkles(),
            ],
          ),
        );
      },
    );
  }
}
