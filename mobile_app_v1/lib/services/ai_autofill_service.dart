import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config.dart';

/// Kategori yang sah (sama dengan `03_Testing/01_app-bagsense/label_barang.json`
/// dan `CATEGORIES` dalam proxy Apps Script).
const List<String> kAiCategories = <String>[
  'Elektronik',
  'Dokumen',
  'Buku',
  'Pakaian',
  'Makanan/Minuman',
  'Lain-lain',
];

class AiAutofillException implements Exception {
  AiAutofillException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Cadangan AI: nama terbaik, sehingga 3 calon nama, dan satu kategori.
class AiSuggestion {
  const AiSuggestion({
    required this.name,
    required this.candidates,
    required this.category,
    this.model,
    this.confidence,
  });

  final String name;
  final List<String> candidates;
  final String category;
  final String? model;

  /// Model confidence 0..1 when the proxy sends it; null when it does not.
  final double? confidence;

  /// Low confidence (< 0.5) — the UI must warn and let the user correct it.
  bool get lowConfidence => confidence != null && confidence! < 0.5;

  @override
  String toString() => 'AiSuggestion(name: $name, candidates: $candidates, category: $category)';
}

/// Client untuk proxy AI (Apps Script) — hantar gambar base64, terima cadangan.
class AiAutofillService {
  AiAutofillService({http.Client? client, this.timeout = const Duration(seconds: 45)})
      : _client = client ?? http.Client();

  final http.Client _client;

  /// Per-request timeout (overridable in tests).
  final Duration timeout;

  Future<AiSuggestion> suggestFromImage(Uint8List imageBytes, {String mime = 'image/jpeg'}) async {
    final String body = jsonEncode(<String, String>{
      'image': base64Encode(imageBytes),
      'mime': mime,
      if (AppConfig.aiSharedToken.isNotEmpty) 'token': AppConfig.aiSharedToken,
    });

    try {
      // Apps Script Web App balas POST dengan 302 ke script.googleusercontent.com.
      // Dart HttpClient tak ikut redirect untuk POST, jadi kita ikut manual:
      // POST (followRedirects=false) -> 302 Location -> GET -> JSON.
      final http.Request req = http.Request('POST', Uri.parse(AppConfig.aiProxyUrl))
        ..followRedirects = false
        ..headers['Content-Type'] = 'text/plain;charset=utf-8'
        ..body = body;
      final http.StreamedResponse first =
          await _client.send(req).timeout(timeout);

      if (_isRedirect(first.statusCode)) {
        final String? loc = first.headers['location'];
        await first.stream.drain<void>();
        if (loc == null || loc.isEmpty) {
          throw AiAutofillException('redirect_tanpa_location');
        }
        final http.Response resp =
            await _client.get(Uri.parse(loc)).timeout(timeout);
        if (resp.statusCode != 200) {
          throw AiAutofillException('HTTP ${resp.statusCode}');
        }
        return parseResponse(resp.body);
      }

      final String text = await first.stream.bytesToString();
      if (first.statusCode != 200) {
        throw AiAutofillException('HTTP ${first.statusCode}');
      }
      return parseResponse(text);
    } on TimeoutException {
      throw AiAutofillException('timeout');
    } on AiAutofillException {
      rethrow;
    } catch (_) {
      throw AiAutofillException('network');
    }
  }

  static bool _isRedirect(int code) =>
      code == 301 || code == 302 || code == 303 || code == 307 || code == 308;

  /// Mentafsir balasan proxy: {"ok":true,"name":...,"candidates":[...],"category":...}.
  static AiSuggestion parseResponse(String body) {
    dynamic data;
    try {
      data = jsonDecode(body);
    } catch (_) {
      throw AiAutofillException('bad_json');
    }
    if (data is! Map<String, dynamic>) {
      throw AiAutofillException('bad_json');
    }
    if (data['ok'] != true) {
      throw AiAutofillException('proxy: ${data['error'] ?? 'unknown'}');
    }

    final String name = (data['name'] as String? ?? '').trim();
    if (name.isEmpty) {
      throw AiAutofillException('empty_name');
    }

    final List<String> cands = <String>[];
    final dynamic rawCands = data['candidates'];
    if (rawCands is List) {
      for (final dynamic c in rawCands) {
        final String s = (c as String? ?? '').trim();
        if (s.isNotEmpty && !cands.any((String e) => e.toLowerCase() == s.toLowerCase())) {
          cands.add(s);
        }
      }
    }
    if (cands.isEmpty) {
      cands.add(name);
    } else if (cands.first.toLowerCase() != name.toLowerCase()) {
      cands.insert(0, name);
    }

    String category = (data['category'] as String? ?? '').trim();
    if (!kAiCategories.contains(category)) {
      final Iterable<String> hit =
          kAiCategories.where((String c) => c.toLowerCase() == category.toLowerCase());
      category = hit.isNotEmpty ? hit.first : 'Lain-lain';
    }

    final dynamic rawConf = data['confidence'];
    final double? confidence = rawConf is num ? rawConf.toDouble() : null;

    return AiSuggestion(
      name: name,
      candidates: cands.take(3).toList(growable: false),
      category: category,
      model: data['model'] as String?,
      confidence: confidence,
    );
  }
}
