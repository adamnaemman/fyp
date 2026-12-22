import 'dart:async';

import 'package:flutter/material.dart';

import '../services/permission_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_bar.dart';
import '../widgets/permission_gate.dart';

/// v5 screen "1b · Mencari beg": scanning state while connecting to the bag.
/// Auto-returns to the Connect tab (now connected, screen 4) when paired.
class SearchingScreen extends StatefulWidget {
  const SearchingScreen({super.key, required this.state, this.deviceId});

  final AppState state;

  /// The known bag the user tapped (`BagSense-9A99`); null = scan for any.
  final String? deviceId;

  @override
  State<SearchingScreen> createState() => _SearchingScreenState();
}

class _SearchingScreenState extends State<SearchingScreen> {
  bool _wasConnected = false;
  bool _timedOut = false;
  Timer? _timeoutTimer;

  static const Duration _kSearchTimeout = Duration(seconds: 8);

  @override
  void initState() {
    super.initState();
    _wasConnected = widget.state.isConnected;
    widget.state.addListener(_onState);
    if (!_wasConnected) {
      _armTimeout();
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  void _armTimeout() {
    _timeoutTimer?.cancel();
    _timeoutTimer = Timer(_kSearchTimeout, () {
      if (mounted && !widget.state.isConnected) {
        setState(() => _timedOut = true);
      }
    });
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    widget.state.removeListener(_onState);
    super.dispose();
  }

  Future<void> _start() async {
    if (!mounted) return;
    setState(() => _timedOut = false);
    _armTimeout();
    if (widget.state.requiresNearby && !widget.state.nearbyGranted) {
      final bool ok = await ensurePermission(context, widget.state, AppPerm.nearby);
      if (!ok || !mounted) return;
    }
    try {
      await widget.state.connectBag(deviceId: widget.deviceId);
    } catch (_) {
      if (mounted) setState(() => _timedOut = true);
    }
    _leaveIfConnected();
  }

  void _onState() {
    _leaveIfConnected();
  }

  void _leaveIfConnected() {
    if (!mounted) return;
    if (!_wasConnected && widget.state.isConnected) {
      _wasConnected = true;
      _timeoutTimer?.cancel();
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
                        if (_timedOut) ...<Widget>[
                          const Icon(Icons.search_off_rounded, size: 44, color: BS.alert),
                          const SizedBox(height: 12),
                          Text(
                            s.t('beg.searchTimeoutT'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.ink),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.t('beg.searchTimeoutB'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.4),
                          ),
                        ] else ...<Widget>[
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
                              'name': s.selectedDevice ?? s.t('searching.anyName'),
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
