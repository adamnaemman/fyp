import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/nav_bar.dart';

/// v5 screen "2g · Peta lokasi": big map, left-behind alert switch, directions.
class LocationMapScreen extends StatelessWidget {
  const LocationMapScreen({super.key, required this.state, required this.itemName});

  final AppState state;
  final String itemName;

  String _mapsUrl(LastSeenLocation last) =>
      'https://www.google.com/maps/search/?api=1&query=${last.lat.toStringAsFixed(5)},${last.lng.toStringAsFixed(5)}';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext ctx, _) {
        final LastSeenLocation? last = state.lastSeenFor(itemName);
        if (last == null) {
          return BgScaffold(
            bottom: BottomNav(state: state, active: 2),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ScreenHeader(
                    title: state.t('map.title'),
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 20),
                  Text(state.t('lastSeen.noneYet'), style: const TextStyle(color: BS.ink2, height: 1.5)),
                ],
              ),
            ),
          );
        }
        final String time12 = '${L.clock(last.time)} ${L.dayPart(last.time, state.lang)}';
        return BgScaffold(
          bottom: BottomNav(state: state, active: 2),
          child: Stack(
            children: <Widget>[
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: <Widget>[
                  ScreenHeader(
                    title: state.t('map.title'),
                    subtitle: state.t('map.sub', args: <String, String>{'name': itemName, 'time': time12}),
                    titleSize: 27,
                    onBack: () => Navigator.of(ctx).maybePop(),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    onTap: () => Navigator.of(ctx).maybePop(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const MapCard(height: 232, ring: 150, pin: 44),
                        const SizedBox(height: 10),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    last.label,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: BS.ink),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    state.t('map.timeLine', args: <String, String>{
                                      'time': time12,
                                      'm': '${last.accuracyM}',
                                    }),
                                    style: const TextStyle(fontSize: 12, color: BS.kicker),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            PillTag.alert('${last.distanceKm} km'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.t('map.note'),
                          style: const TextStyle(fontSize: 11, color: BS.ink2, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                state.t('map.alertTitle'),
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: BS.ink),
                              ),
                              const SizedBox(height: 1),
                              Text(state.t('map.alertSub'), style: const TextStyle(fontSize: 11, color: BS.kicker)),
                            ],
                          ),
                        ),
                        BSSwitch(
                          value: state.leftBehindAlert,
                          onChanged: state.setLeftBehindAlert,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  PillButton(
                    label: state.t('map.directions'),
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: _mapsUrl(last)));
                      if (!ctx.mounted) return;
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(content: Text(state.t('lastSeen.copied'))),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  PillButton(
                    label: state.t('map.share'),
                    primary: false,
                    onTap: () async {
                      await Clipboard.setData(
                        ClipboardData(
                          text: '$itemName · ${last.label} · ${last.lat.toStringAsFixed(5)},${last.lng.toStringAsFixed(5)} · $_mapsUrl(last)',
                        ),
                      );
                      if (!ctx.mounted) return;
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(content: Text(state.t('lastSeen.shared'))),
                      );
                    },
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
