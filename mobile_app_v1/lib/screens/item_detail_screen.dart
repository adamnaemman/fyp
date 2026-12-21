import 'package:flutter/material.dart';

import '../l10n.dart';
import '../models/item.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/confirm_remove.dart';
import '../widgets/common.dart';

/// v5 screen "2b · Butiran tag".
class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key, required this.state, required this.itemName});

  final AppState state;
  final String itemName;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext ctx, _) {
        final Item? item = state.itemByName(itemName);
        if (item == null) {
          return const BgScaffold(child: SizedBox.shrink());
        }
        return BgScaffold(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: ScreenHeader(
                  title: item.name,
                  subtitle: state.t('missing.kicker'),
                  onBack: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Kicker(state.t('item.details')),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              RoundIcon(
                                icon: item.present ? Icons.check_rounded : Icons.close_rounded,
                                bg: item.present ? BS.greenTint : const Color(0xFFF9D7CB),
                                fg: item.present ? BS.olive : BS.alert,
                                size: 44,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.name,
                                        style: const TextStyle(
                                            fontSize: 18, fontWeight: FontWeight.w600, color: BS.ink)),
                                    const SizedBox(height: 2),
                                    PillTag(
                                      L.categoryLabel(item.category, state.lang),
                                      bg: BS.chip,
                                      fg: BS.ink2,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          InfoRow(label: state.t('item.epc'), value: item.epc),
                          InfoRow(
                            label: state.t('item.pocket'),
                            value: state.t('pocket.${item.pocket}.place'),
                          ),
                          InfoRow(
                            label: state.t('item.lastRead'),
                            value: item.lastSeen == null
                                ? state.t('item.neverRead')
                                : state.timeLabel(item.lastSeen!),
                          ),
                          if (item.lastRssi != null)
                            InfoRow(label: 'RSSI', value: '${item.lastRssi} dBm'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    PillButton(
                      label: state.t('item.changeLocation'),
                      primary: false,
                      icon: Icons.edit_location_alt_rounded,
                      onTap: () => showPocketPicker(context, state, item.name),
                    ),
                    const SizedBox(height: 10),
                    PillButton(
                      label: state.t('item.remove'),
                      primary: false,
                      icon: Icons.delete_outline_rounded,
                      onTap: () async {
                        final bool ok = await confirmRemoveItem(context, state, item.name);
                        if (!ok || !context.mounted) return;
                        state.removeItem(item.name);
                        Navigator.of(context).pop();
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
