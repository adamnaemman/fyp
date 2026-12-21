/// Konfigurasi app (Modul M2 — AI auto-fill).
///
/// [aiProxyUrl] ialah URL Web App Google Apps Script yang berakhir dengan
/// `/exec`. Skrip proxy menyimpan API key DeepSeek dalam Script Properties
/// (API key itu sendiri TIDAK pernah berada dalam APK).
class AppConfig {
  AppConfig._();

  static const String aiProxyUrl =
      'https://script.google.com/macros/s/AKfycbyXsaBsHHjQnjzAs_U2G0felYbl4s2P2gNyMrKRTLkaPWt8jW7iMj9LOXuoFGeDasQc/exec';

  /// Kata laluan kongsi dengan proxy (`SHARED_TOKEN` dalam Script Properties).
  /// Bukan API key DeepSeek.
  static const String aiSharedToken = 'bagsense2026';

  /// Benar bila URL proxy sudah diisi (bukan placeholder).
  static bool get aiConfigured => aiProxyUrl.startsWith('https://') && aiProxyUrl.contains('/exec');
}
