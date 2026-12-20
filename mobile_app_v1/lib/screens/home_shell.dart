import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/tour_overlay.dart';
import 'connect_tab.dart';
import 'lists_tab.dart';
import 'search_tab.dart';
import 'settings_tab.dart';

/// Home shell with the v5 bottom navigation (Beg / Senarai / Cari / Tetapan).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.state, this.showTour = false});

  final AppState state;
  final bool showTour;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  late bool _tour = widget.showTour;

  @override
  Widget build(BuildContext context) {
    final AppState s = widget.state;
    return ListenableBuilder(
      listenable: s,
      builder: (BuildContext context, _) {
        return Stack(
          children: [
            Scaffold(
              backgroundColor: BS.bgLow,
              body: BgScaffold(
                child: IndexedStack(
                  index: _index,
                  children: <Widget>[
                    ConnectTab(state: s),
                    ListsTab(state: s),
                    SearchTab(state: s),
                    SettingsTab(
                      state: s,
                      onReplayTour: () => setState(() => _tour = true),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: _NavBar(
                index: _index,
                state: s,
                onTap: (int i) => setState(() => _index = i),
              ),
            ),
            if (_tour)
              TourOverlay(
                state: s,
                onDone: () => setState(() => _tour = false),
              ),
          ],
        );
      },
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.state, required this.onTap});

  final int index;
  final AppState state;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final List<List<Object>> tabs = <List<Object>>[
      <Object>[Icons.backpack_rounded, 'tab.beg'],
      <Object>[Icons.checklist_rounded, 'tab.lists'],
      <Object>[Icons.location_on_rounded, 'tab.find'],
      <Object>[Icons.settings_rounded, 'tab.settings'],
    ];
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xF2FFFBF6),
        border: Border(top: BorderSide(color: BS.line, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (int i = 0; i < tabs.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: _NavItem(
                      icon: tabs[i][0] as IconData,
                      label: state.t(tabs[i][1] as String),
                      active: i == index,
                      badge: i == 2 && state.hasMissing ? state.missingItems.length : 0,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.active, this.badge = 0});

  final IconData icon;
  final String label;
  final bool active;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final Color col = active ? BS.accent : const Color(0xFFA08B7C);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icon, size: 22, color: col),
            if (badge > 0)
              Positioned(
                right: -7,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(color: BS.alert, borderRadius: BorderRadius.circular(8)),
                  child: Text('$badge',
                      style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(fontSize: 10, fontWeight: active ? FontWeight.w600 : FontWeight.w500, color: col),
        ),
      ],
    );
  }
}
