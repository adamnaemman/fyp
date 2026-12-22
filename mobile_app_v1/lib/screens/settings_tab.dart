import 'package:flutter/material.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/nav_bar.dart';
import 'permissions_screen.dart';
import 'sync_wifi_screen.dart';

/// Tab 4 — Settings (v5 screen "7 · Settings"): language chips, about, module
/// scope, BLE contract, version and permissions.
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final List<String> moduleKeys = <String>['settings.m1', 'settings.m2', 'settings.m3', 'settings.m4'];
    final String versionLine = state.t('settings.versionLine', args: <String, String>{
      'v': kAppVersion,
      'date': L.dayMonthYear(DateTime(2026, 12, 4), state.lang),
    });
    return Stack(
      children: <Widget>[
        ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: <Widget>[
            Text(
              state.t('settings.title'),
              style: const TextStyle(fontFamily: 'SonsieOne', fontSize: 34, color: BS.ink, height: 1.2),
            ),
            const SizedBox(height: 2),
            Row(
              children: <Widget>[
                Text(
                  state.t('settings.language'),
                  style: const TextStyle(fontSize: 12, color: BS.ink2),
                ),
                const SizedBox(width: 6),
                _LangChip(label: L.bm, selected: state.lang == L.bm, onTap: () => state.setLanguage(L.bm)),
                const SizedBox(width: 6),
                _LangChip(label: L.en, selected: state.lang == L.en, onTap: () => state.setLanguage(L.en)),
              ],
            ),
            const SizedBox(height: 8),
            _Section(
              title: state.t('settings.aboutTitle'),
              onTap: () {
                state.startTour();
                goTab(context, 0);
              },
              children: <Widget>[
                Text(
                  state.t('settings.about'),
                  style: const TextStyle(fontSize: 13, color: BS.ink, height: 1.5),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _Section(
              title: state.t('settings.modules'),
              children: <Widget>[
                for (int i = 0; i < moduleKeys.length; i++)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 4),
                    child: Text(
                      state.t(moduleKeys[i]),
                      style: TextStyle(
                        fontSize: i == moduleKeys.length - 1 ? 13 : 14,
                        fontWeight: i == moduleKeys.length - 1 ? FontWeight.w400 : FontWeight.w500,
                        color: i == moduleKeys.length - 1 ? BS.ink2 : BS.ink,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _Section(
              title: state.t('settings.bleTitle'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => SyncWifiScreen(state: state)),
              ),
              children: <Widget>[
                Text(state.t('settings.bleService'), style: const TextStyle(fontSize: 12, color: BS.ink)),
                Text(state.t('settings.bleEpc'), style: const TextStyle(fontSize: 12, color: BS.ink)),
                Text(state.t('settings.bleControl'), style: const TextStyle(fontSize: 12, color: BS.ink)),
                Text(state.t('settings.bleStatus'), style: const TextStyle(fontSize: 12, color: BS.ink)),
                Text(state.t('settings.bleMtu'), style: const TextStyle(fontSize: 12, color: BS.ink2)),
              ],
            ),
            const SizedBox(height: 8),
            _Section(
              title: state.t('settings.versionTitle'),
              children: <Widget>[
                Text(versionLine, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: BS.ink)),
                const SizedBox(height: 4),
                Text(state.t('settings.testLine'), style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.4)),
              ],
            ),
            const SizedBox(height: 8),
            _Section(
              title: state.t('settings.permissionsTitle'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PermissionsScreen(state: state, onNext: () => Navigator.of(context).maybePop()),
                ),
              ),
              children: <Widget>[
                Text(
                  state.t('settings.permissionsBody'),
                  style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.5),
                ),
              ],
            ),
          ],
        ),
        const Sparkles(),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, this.onTap});

  final String title;
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: BS.ink2,
            ),
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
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
        height: 25,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(colors: <Color>[BS.coral, BS.coralSoft])
              : null,
          color: selected ? null : BS.cardSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xAAFFFFFF) : const Color(0xFFF0D5C6),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? BS.textOnPrimary : BS.inkMuted,
          ),
        ),
      ),
    );
  }
}
