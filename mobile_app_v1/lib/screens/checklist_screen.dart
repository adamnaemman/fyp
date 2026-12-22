import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/nav_bar.dart';
import '../widgets/tour_overlay.dart';
import 'checklist_body.dart';
import 'missing_screen.dart';

/// Standalone "2 · Checklist" route (used by the tour step 2). In the normal
/// flow the same [ChecklistSection] is embedded in the Beg tab.
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key, required this.state});

  final AppState state;

  Future<void> _tourNext(BuildContext context) async {
    final String name = state.missingItems.isNotEmpty ? state.missingItems.first.name : state.items.first.name;
    state.setTourStep(3);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => MissingScreen(state: state, itemName: name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
        return Stack(
          children: <Widget>[
            BgScaffold(
              bottom: BottomNav(state: state, active: 0),
              child: Stack(
                children: <Widget>[
                  ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: <Widget>[ChecklistSection(state: state, showTitle: true)],
                  ),
                  const Sparkles(),
                ],
              ),
            ),
            if (state.tourStep == 2)
              TourOverlay(
                state: state,
                step: 2,
                onNext: () => _tourNext(context),
                onSkip: () => state.setTourStep(null),
              ),
          ],
        );
      },
    );
  }
}
