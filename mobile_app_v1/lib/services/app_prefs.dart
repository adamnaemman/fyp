import 'package:shared_preferences/shared_preferences.dart';

/// Small persistent flag/store (onboarding done, assistant notice dismissed,
/// bag labels / forgotten bags, dismissed add-item suggestions).
///
/// The real store uses `shared_preferences` (loaded once in `main()` before
/// `runApp`). Tests and platforms without the plugin use [AppPrefs.memory].
class AppPrefs {
  AppPrefs._(this._sp, this._mem);

  static const String kOnboardingDone = 'onboarding_done_v1';
  static const String kAssistantNoticeSeen = 'assistant_notice_seen_v1';
  static const String kForgottenBags = 'forgotten_bags_v1';
  static const String kDismissedSuggestions = 'dismissed_suggestions_v1';
  static const String kBagLabelPrefix = 'bag_label_v1_';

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
    final Object? v = _sp?.get(key) ?? _mem[key];
    return v is bool ? v : false;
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

  String? _getString(String key) {
    final Object? v = _sp?.get(key) ?? _mem[key];
    return v is String ? v : null;
  }

  Future<void> _setString(String key, String value) async {
    _mem[key] = value;
    final SharedPreferences? sp = _sp;
    if (sp != null) {
      try {
        await sp.setString(key, value);
      } catch (_) {}
    }
  }

  Future<void> _remove(String key) async {
    _mem.remove(key);
    final SharedPreferences? sp = _sp;
    if (sp != null) {
      try {
        await sp.remove(key);
      } catch (_) {}
    }
  }

  List<String> _getStringList(String key) {
    final Object? v = _sp?.get(key) ?? _mem[key];
    if (v is List) return v.whereType<String>().toList(growable: false);
    return const <String>[];
  }

  Future<void> _setStringList(String key, List<String> value) async {
    _mem[key] = List<String>.from(value);
    final SharedPreferences? sp = _sp;
    if (sp != null) {
      try {
        await sp.setStringList(key, value);
      } catch (_) {}
    }
  }

  /// True once the user finished or skipped the onboarding flow.
  bool get onboardingDone => _getBool(kOnboardingDone);

  Future<void> setOnboardingDone() => _setBool(kOnboardingDone, true);

  /// True once the user tapped GOT IT on the Assistant AI-service notice.
  bool get assistantNoticeSeen => _getBool(kAssistantNoticeSeen);

  Future<void> setAssistantNoticeSeen() => _setBool(kAssistantNoticeSeen, true);

  // ------------------------------------------------------------ per-bag data
  /// Custom label for a bag (shown with the id in small text), or null.
  String? bagLabel(String bagId) => _getString('$kBagLabelPrefix$bagId');

  Future<void> setBagLabel(String bagId, String label) {
    final String trimmed = label.trim();
    if (trimmed.isEmpty) return _remove('$kBagLabelPrefix$bagId');
    return _setString('$kBagLabelPrefix$bagId', trimmed);
  }

  /// Bags the user forgot (removed from the nearby list).
  List<String> get forgottenBags => _getStringList(kForgottenBags);

  Future<void> forgetBag(String bagId) {
    final List<String> next = <String>[...forgottenBags.where((String b) => b != bagId), bagId];
    return _setStringList(kForgottenBags, next);
  }

  // -------------------------------------------------- add-item suggestions
  /// Candidate names the user dismissed with the small "x".
  List<String> get dismissedSuggestions => _getStringList(kDismissedSuggestions);

  Future<void> dismissSuggestion(String name) {
    final List<String> next = <String>[
      ...dismissedSuggestions.where((String n) => n != name),
      name,
    ];
    return _setStringList(kDismissedSuggestions, next);
  }
}
