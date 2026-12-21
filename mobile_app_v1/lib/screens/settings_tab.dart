import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Tab 4 — Settings (language toggle, history, modules, diagnostics, about).
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key, required this.state, required this.onReplayTour});

  final AppState state;
  final VoidCallback onReplayTour;

  String _logLine(LogEntry e) {
    switch (e.type) {
      case LogType.scan:
        return state.t('settings.evScan', args: <String, String>{
          'time': state.timeLabel(e.time),
          'a': '${e.present ?? 0}',
          'b': '${e.total ?? 0}',
        });
      case LogType.missing:
        return state.t('settings.evMissing', args: <String, String>{'name': e.itemName ?? ''});
      case LogType.added:
        return state.t('settings.evAdded', args: <String, String>{'name': e.itemName ?? ''});
      case LogType.pocket:
        return '${e.itemName ?? ''} · ${state.t('item.pocket')} ${state.t('lastSeen.saved').toLowerCase()}';
      case LogType.removed:
        return state.t('settings.evRemoved', args: <String, String>{'name': e.itemName ?? ''});
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<LogEntry> log = state.log;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        ScreenHeader(title: state.t('settings.title'), subtitle: state.t('settings.langNote')),
        const SizedBox(height: 14),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(state.t('settings.language'),
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: BS.ink)),
              ),
              _LangChip(
                label: L.bm,
                selected: state.lang == L.bm,
                onTap: () => state.setLanguage(L.bm),
              ),
              const SizedBox(width: 6),
              _LangChip(
                label: L.en,
                selected: state.lang == L.en,
                onTap: () => state.setLanguage(L.en),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Kicker(state.t('settings.history')),
              const SizedBox(height: 8),
              if (log.isEmpty)
                Text(state.t('settings.historyEmpty'), style: const TextStyle(fontSize: 12.5, color: BS.ink2))
              else
                for (final LogEntry e in log.take(4))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 58,
                          child: Text(state.timeLabel(e.time),
                              style: const TextStyle(fontSize: 11.5, color: BS.ink2)),
                        ),
                        Expanded(
                          child: Text(_logLine(e),
                              style: const TextStyle(fontSize: 12.5, color: BS.ink, height: 1.3)),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Kicker(state.t('settings.modules')),
              const SizedBox(height: 6),
              for (final String k in <String>[
                'settings.m1',
                'settings.m2',
                'settings.m3',
                'settings.m4',
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Text(state.t(k), style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.3)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Kicker(state.t('settings.diag')),
              const SizedBox(height: 6),
              InfoRow(label: state.t('settings.version'), value: '1.1.3 (build 7)'),
              InfoRow(
                label: state.t('settings.bluetooth'),
                value: state.isConnected ? state.t('settings.connected') : state.t('settings.disconnected'),
              ),
              InfoRow(
                label: state.t('settings.lastSync'),
                value: state.lastSync == null ? state.t('settings.never') : state.timeLabel(state.lastSync!),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(state.t('settings.mock'),
                        style: const TextStyle(fontSize: 12.5, color: BS.ink2)),
                  ),
                  Switch(
                    value: state.mockOn,
                    activeTrackColor: const Color(0xFFF2A28F),
                    activeThumbColor: BS.coral,
                    onChanged: (bool v) => state.toggleMock(v),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Kicker(state.t('settings.aboutTitle')),
              const SizedBox(height: 6),
              Text(state.t('settings.about'), style: const TextStyle(fontSize: 12.5, color: BS.ink2, height: 1.45)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PillButton(
          label: state.t('settings.tourReplay'),
          primary: false,
          height: 46,
          icon: Icons.tour_rounded,
          onTap: onReplayTour,
        ),
      ],
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(colors: [Color(0xFFE64B2E), Color(0xFFF27267)])
              : null,
          color: selected ? null : const Color(0xE6FFFFFF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? const Color(0xAAFFFFFF) : const Color(0xFFF0D5C6)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? const Color(0xFFFFFBF4) : const Color(0xFFA08B7C),
          ),
        ),
      ),
    );
  }
}
