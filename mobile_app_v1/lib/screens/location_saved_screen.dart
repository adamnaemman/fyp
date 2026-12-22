import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'change_location_screen.dart';
import 'last_seen_screen.dart';

/// v5 screen "2d · Lokasi disimpan": success state after a pocket change.
class LocationSavedScreen extends StatelessWidget {
  const LocationSavedScreen({
    super.key,
    required this.state,
    required this.itemName,
    required this.oldPocket,
    required this.newPocket,
  });

  final AppState state;
  final String itemName;
  final String oldPocket;
  final String newPocket;

  @override
  Widget build(BuildContext context) {
    final String newPlace = state.t('pocket.$newPocket.place');
    final String oldPlace = state.t('pocket.$oldPocket.place');
    return BgScaffold(
      child: Stack(
        children: <Widget>[
          ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: <Widget>[
              ScreenHeader(
                title: state.t('locSaved.title'),
                subtitle: state.t('locSaved.sub', args: <String, String>{'name': itemName, 'pocket': newPlace}),
                titleSize: 27,
              ),
              const SizedBox(height: 12),
              const Center(child: CheckBubble(size: 56)),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  itemName,
                  style: const TextStyle(fontFamily: 'SonsieOne', fontSize: 30, color: BS.ink, height: 1.2),
                ),
              ),
              const SizedBox(height: 2),
              Center(
                child: Text(
                  state.t('locSaved.nowIn', args: <String, String>{'pocket': newPlace}),
                  style: const TextStyle(fontSize: 13, color: BS.ink2),
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Kicker(state.t('locSaved.summary')),
                    const SizedBox(height: 6),
                    _summaryRow(state.t('locSaved.before'), oldPlace),
                    const Sep(margin: EdgeInsets.symmetric(vertical: 6)),
                    _summaryRow(state.t('locSaved.now'), newPlace, emphasis: true),
                    const Sep(margin: EdgeInsets.symmetric(vertical: 6)),
                    _summaryRow(
                      state.t('locSaved.saved'),
                      state.t('locSaved.at', args: <String, String>{'time': L.clock(state.now)}),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Text(
                  state.t('locSaved.note', args: <String, String>{'name': itemName, 'p': newPocket}),
                  style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.5),
                ),
              ),
              const SizedBox(height: 16),
              PillButton(
                label: state.t('locSaved.done'),
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(builder: (_) => LastSeenScreen(state: state, itemName: itemName)),
                ),
              ),
              const SizedBox(height: 12),
              PillButton(
                label: state.t('locSaved.again'),
                primary: false,
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(builder: (_) => ChangeLocationScreen(state: state, itemName: itemName)),
                ),
              ),
            ],
          ),
          const Sparkles(),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool emphasis = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: BS.kicker)),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: emphasis ? FontWeight.w600 : FontWeight.w500,
                color: emphasis ? BS.accent : BS.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
