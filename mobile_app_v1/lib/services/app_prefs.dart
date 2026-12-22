import 'package:shared_preferences/shared_preferences.dart';

/// Small persistent flag store (onboarding done, assistant notice dismissed).
///
/// The real store uses `shared_preferences` (loaded once in `main()` before
/// `runApp`). Tests and platforms without the plugin use [AppPrefs.memory].
class AppPrefs {
  AppPrefs._(this._sp, this._mem);

  static const String kOnboardingDone = 'onboarding_done_v1';
  static const String kAssistantNoticeSeen = 'assistant_notice_seen_v1';

  final SharedPreferences? _sp;
  final Map<String, Object?> _mem;

  /// Loads the on-device store; falls back to memory if the plugin is missing.
  static Future<AppPrefs> load() async {
    try {
      return AppPrefs._(await SharedPreferences.getInstance(), <String, Object?>{});
    } catch (_) {
      return AppPrefs.memory();
    }
  }

  /// In-memory store (default for tests).
  factory AppPrefs.memory([Map<String, Object?>? values]) =>
      AppPrefs._(null, <String, Object?>{...?values});

  bool _getBool(String key) {
    final bool? v = _sp?.getBool(key);
    if (v != null) return v;
    return _mem[key] as bool? ?? false;
  }

  Future<void> _setBool(String key, bool value) async {
    _mem[key] = value;
    final SharedPreferences? sp = _sp;
    if (sp != null) {
      try {
        await sp.setBool(key, value);
      } catch (_) {
        // keep the in-memory value if the platform write fails
      }
    }
  }

  /// True once the user finished or skipped the onboarding flow.
  bool get onboardingDone => _getBool(kOnboardingDone);

  Future<void> setOnboardingDone() => _setBool(kOnboardingDone, true);

  /// True once the user tapped GOT IT on the Assistant AI-service notice.
  bool get assistantNoticeSeen => _getBool(kAssistantNoticeSeen);

  Future<void> setAssistantNoticeSeen() => _setBool(kAssistantNoticeSeen, true);
}
