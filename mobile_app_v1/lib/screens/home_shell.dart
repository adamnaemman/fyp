import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/nav_bar.dart';
import '../widgets/tour_overlay.dart';
import 'beg_tab.dart';
import 'checklist_screen.dart';
import 'find_hub_screen.dart';
import 'lists_tab.dart';
import 'settings_tab.dart';

/// Home shell with the v5 bottom navigation (Beg / Senarai / Cari / Tetapan).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.state});

  final AppState state;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    gTabIndex.value = 0;
    _index = 0;
    gTabIndex.addListener(_onTab);
  }

  @override
  void dispose() {
    gTabIndex.removeListener(_onTab);
    super.dispose();
  }

  void _onTab() {
    if (!mounted) return;
    setState(() => _index = gTabIndex.value);
  }

  void _tourNext() {
    final AppState s = widget.state;
    s.setTourStep(2);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ChecklistScreen(state: s)),
    );
  }

  void _tourSkip() {
    widget.state.setTourStep(null);
  }

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    return ListenableBuilder(
      listenable: s,
      builder: (BuildContext context, _) {
        final bool showTour = s.tourStep == 1 && _index == 0;
        return Stack(
          children: <Widget>[
            BgScaffold(
              bottom: BottomNav(state: s, active: _index),
              child: IndexedStack(
                index: _index,
                children: <Widget>[
                  BegTab(state: s),
                  ListsTab(state: s),
                  FindHubScreen(state: s),
                  SettingsTab(state: s),
                ],
              ),
            ),
            if (showTour)
              TourOverlay(
                state: s,
                step: 1,
                onNext: _tourNext,
                onSkip: _tourSkip,
              ),
          ],
        );
      },
    );
  }
}
