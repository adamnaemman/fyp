import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/nav_bar.dart';
import 'diagnostics_screen.dart';
import 'permissions_screen.dart';

/// Tab 4 — Settings: language, app mode (simulator / real BLE), missing-item
/// alerts, demo scenarios, CSV/JSON export, permissions, diagnostics
/// (BLE contract + version moved to their own sub-screen), privacy note and
/// "Delete my data".
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key, required this.state});

  final AppState state;

  Future<void> _export(BuildContext context, {required bool csv}) async {
    final String fmt = csv ? 'CSV' : 'JSON';
    final String data = csv ? state.exportCsv() : state.exportJson();
    bool ok = true;
    try {
      await Clipboard.setData(ClipboardData(text: data));
    } catch (_) {
      ok = false;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok
          ? state.t('settings.exported', args: <String, String>{'fmt': fmt})
          : state.t('settings.exportFail'))),
    );
  }

  Future<void> _deleteAll(BuildContext context) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        backgroundColor: BS.card,
        title: Text(state.t('settings.deleteT'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: BS.ink)),
        content: Text(state.t('settings.deleteB'), style: const TextStyle(fontSize: 13, height: 1.4, color: BS.ink2)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(state.t('cancel'), style: const TextStyle(color: BS.ink2, fontWeight: FontWeight.w600)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(state.t('settings.deleteYes'), style: const TextStyle(color: BS.alert, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    state.deleteAllData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.t('settings.deleted'))));
  }

  void _demo(BuildContext context, String id) {
    state.applyScenario(id);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.t('settings.demoDone'))));
  }

  @override
  Widget build(BuildContext context) {
    final List<String> moduleKeys = <String>['settings.m1', 'settings.m2', 'settings.m3', 'settings.m4'];
    return ListenableBuilder(
      listenable: state,
      builder: (BuildContext context, _) {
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
                    Text(state.t('settings.language'), style: const TextStyle(fontSize: 12, color: BS.ink2)),
                    const SizedBox(width: 6),
                    _LangChip(label: L.bm, selected: state.lang == L.bm, onTap: () => state.setLanguage(L.bm)),
                    const SizedBox(width: 6),
                    _LangChip(label: L.en, selected: state.lang == L.en, onTap: () => state.setLanguage(L.en)),
                  ],
                ),
                const SizedBox(height: 8),
                // App mode: simulator (mock BLE, no hardware) or real BLE.
                _Section(
                  title: state.t('settings.simulatorTitle'),
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(state.t('settings.simulator'), style: const TextStyle(fontSize: 13, color: BS.ink)),
                              const SizedBox(height: 1),
                              Text(state.t('settings.simulatorSub'), style: const TextStyle(fontSize: 11, color: BS.ink2)),
                            ],
                          ),
                        ),
                        BSSwitch(
                          value: !state.isSimulatorMode,
                          onChanged: (bool hardware) => state.setSimulatorMode(!hardware),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Missing-item alerts (Android 13+ asks for notifications here).
                _Section(
                  title: state.t('settings.alertsTitle'),
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(state.t('settings.alertToggle'), style: const TextStyle(fontSize: 13, color: BS.ink)),
                        ),
                        BSSwitch(value: state.leftBehindAlert, onChanged: state.setLeftBehindAlert),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Demo scenarios.
                _Section(
                  title: state.t('settings.demoTitle'),
                  children: <Widget>[
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        SelChip(state.t('settings.demoMissing'), onTap: () => _demo(context, 'missing_two')),
                        SelChip(state.t('settings.demoAll'), onTap: () => _demo(context, 'all_present')),
                        SelChip(state.t('settings.demoForeign'), onTap: () => _demo(context, 'foreign_tag')),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // CSV / JSON export.
                _Section(
                  title: state.t('settings.exportTitle'),
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: PillButton(
                            label: state.t('settings.exportCsv'),
                            height: 44,
                            fontSize: 12,
                            onTap: () => _export(context, csv: true),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: PillButton(
                            label: state.t('settings.exportJson'),
                            primary: false,
                            height: 44,
                            fontSize: 12,
                            onTap: () => _export(context, csv: false),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _Section(
                  title: state.t('settings.introTitle'),
                  children: <Widget>[
                    Text(
                      state.t('settings.introBody'),
                      style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.5),
                    ),
                    const SizedBox(height: 8),
                    PillButton(
                      label: state.t('settings.introButton'),
                      primary: false,
                      height: 44,
                      fontSize: 12,
                      onTap: state.requestIntro,
                    ),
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
                const SizedBox(height: 8),
                _Section(
                  title: state.t('settings.diag'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => DiagnosticsScreen(state: state)),
                  ),
                  children: <Widget>[
                    Text(state.t('settings.diagSub'), style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.5)),
                  ],
                ),
                const SizedBox(height: 8),
                _Section(
                  title: state.t('settings.privacyTitle'),
                  children: <Widget>[
                    Text(state.t('settings.privacy'), style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.5)),
                  ],
                ),
                const SizedBox(height: 8),
                _Section(
                  title: state.t('settings.dangerTitle'),
                  children: <Widget>[
                    Text(state.t('settings.dangerSub'), style: const TextStyle(fontSize: 12, color: BS.ink2, height: 1.5)),
                    const SizedBox(height: 8),
                    PillButton(
                      label: state.t('settings.delete'),
                      primary: false,
                      height: 44,
                      fontSize: 12,
                      onTap: () => _deleteAll(context),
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
                  title: state.t('settings.aboutTitle'),
                  onTap: () {
                    state.startTour();
                    goTab(context, 0);
                  },
                  children: <Widget>[
                    Text(state.t('settings.about'), style: const TextStyle(fontSize: 13, color: BS.ink, height: 1.5)),
                  ],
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
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: selected ? const LinearGradient(colors: <Color>[BS.coral, BS.coralSoft]) : null,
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
            color: selected ? BS.textOnPrimary : BS.ink2,
          ),
        ),
      ),
    );
  }
}
