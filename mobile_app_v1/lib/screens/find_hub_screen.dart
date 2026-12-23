import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/find_widgets.dart';
import '../widgets/nav_bar.dart';
import 'checkpoints_screen.dart';
import 'history_screen.dart';
import 'pocket_map_screen.dart';
import 'search_tab.dart';

/// Tab 3 — "Cari": hub for Find in bag, Pocket map, Last seen and History.
/// Every pushed screen keeps the Cari tab highlighted (active = 2).
class FindHubScreen extends StatelessWidget {
  const FindHubScreen({super.key, required this.state});

  final AppState state;

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        return Stack(
          children: <Widget>[
            ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              children: <Widget>[
                ScreenHeader(
                  title: state.t('tab.find'),
                  subtitle: state.t('findHub.sub'),
                  titleSize: 27,
                ),
                const SizedBox(height: 12),
                FindSummaryCard(state: state),
                const SizedBox(height: 12),
                _HubCard(
                  icon: Icons.location_searching_rounded,
                  title: state.t('find.title'),
                  subtitle: state.t('findHub.findSub'),
                  onTap: () => _push(
                    context,
                    BgScaffold(
                      bottom: BottomNav(state: state, active: 2),
                      child: SearchTab(state: state),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _HubCard(
                  icon: Icons.grid_view_rounded,
                  title: state.t('pocketMap.title'),
                  subtitle: state.t('findHub.pocketSub'),
                  onTap: () => _push(context, PocketMapScreen(state: state)),
                ),
                const SizedBox(height: 10),
                _HubCard(
                  icon: Icons.my_location_rounded,
                  title: state.t('lastSeen.title'),
                  subtitle: state.t('findHub.lastSub'),
                  onTap: () => _push(context, CheckpointsScreen(state: state)),
                ),
                const SizedBox(height: 10),
                _HubCard(
                  icon: Icons.history_rounded,
                  title: state.t('history.title'),
                  subtitle: state.t('findHub.historySub'),
                  onTap: () => _push(context, HistoryScreen(state: state)),
                ),
              ],
            ),
            const Sparkles(),
          ],
        );
      },
    );
  }
}

class _HubCard extends StatelessWidget {
  const _HubCard({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      onTap: onTap,
      child: Row(
        children: <Widget>[
          RoundIcon(icon: icon, bg: BS.peach, fg: BS.kicker, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.ink)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: BS.ink2)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: BS.inkMuted),
        ],
      ),
    );
  }
}
