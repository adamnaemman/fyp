import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';

/// Current tab index of the home shell (0 Beg, 1 Senarai, 2 Cari, 3 Tetapan).
/// Pushed screens with a nav bar set this and pop back to the shell so the
/// tab switch matches the FigCraft prototype.
final ValueNotifier<int> gTabIndex = ValueNotifier<int>(0);

void goTab(BuildContext context, int index) {
  gTabIndex.value = index;
  Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
}

/// Bottom navigation bar (Beg / Senarai / Cari / Tetapan) — FigCraft y=766.
class BottomNav extends StatelessWidget {
  const BottomNav({super.key, required this.state, required this.active});

  final AppState state;
  final int active;

  @override
  Widget build(BuildContext context) {
    final List<List<Object>> tabs = <List<Object>>[
      <Object>[Icons.backpack_rounded, 'tab.beg'],
      <Object>[Icons.check_box_outlined, 'tab.lists'],
      <Object>[Icons.location_on_rounded, 'tab.find'],
      <Object>[Icons.settings_rounded, 'tab.settings'],
    ];
    return Material(
      color: BS.navBg,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: BS.line, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < tabs.length; i++)
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => goTab(context, i),
                        child: _NavItem(
                          icon: tabs[i][0] as IconData,
                          label: state.t(tabs[i][1] as String),
                          active: i == active,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.active});

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final Color col = active ? BS.accent : BS.navInactive;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(icon, size: 22, color: col),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: col,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}
