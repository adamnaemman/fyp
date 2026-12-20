import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// v5 screen "2f · Lokasi terakhir (GPS)" / "2g · Peta lokasi".
class LastSeenScreen extends StatelessWidget {
  const LastSeenScreen({super.key, required this.state, required this.itemName});

  final AppState state;
  final String itemName;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext ctx, _) {
        final Item? item = state.itemByName(itemName);
        final LastSeenLocation? last = state.lastSeenFor(itemName);
        if (last == null) {
          return BgScaffold(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ScreenHeader(title: state.t('lastSeen.title'), onBack: () => Navigator.pop(context)),
                  const SizedBox(height: 20),
                  Text(state.t('find.noMissing'), style: const TextStyle(color: BS.ink2)),
                ],
              ),
            ),
          );
        }
        return BgScaffold(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: ScreenHeader(
                  title: state.t('lastSeen.title'),
                  subtitle: state.t('lastSeen.kicker'),
                  onBack: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    MiniMapCard(height: 200),
                    const SizedBox(height: 12),
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Kicker(state.t('lastSeen.kicker')),
                          const SizedBox(height: 6),
                          Text(
                            state.t('lastSeen.lastSeenAt', args: <String, String>{
                              'name': item?.name ?? itemName,
                              'time': state.timeLabel(last.time),
                            }),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: BS.ink),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.location_on_rounded, size: 18, color: BS.coral),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(last.label,
                                    style: const TextStyle(fontSize: 13, color: BS.ink, fontWeight: FontWeight.w500)),
                              ),
                              PillTag('±${last.accuracyM} m', bg: BS.chip, fg: BS.ink2),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            state.t('lastSeen.note'),
                            style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.4),
                          ),
                          const SizedBox(height: 6),
                          InfoRow(
                            label: state.t('item.pocket'),
                            value: item == null ? '—' : state.t('pocket.${item.pocket}.place'),
                          ),
                          InfoRow(label: 'GPS', value: '${last.lat.toStringAsFixed(5)}, ${last.lng.toStringAsFixed(5)}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    PillButton(
                      label: state.t('lastSeen.openMaps'),
                      icon: Icons.map_rounded,
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: last.mapsQuery));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(state.t('lastSeen.copied'))),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    PillButton(
                      label: state.t('lastSeen.update'),
                      primary: false,
                      icon: Icons.edit_location_alt_rounded,
                      onTap: () async {
                        await showPocketPicker(context, state, itemName);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(state.t('lastSeen.saved'))),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
