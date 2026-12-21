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
  });

  final String name;
  final List<String> candidates;
  final String category;
  final String? model;

  @override
  String toString() => 'AiSuggestion(name: $name, candidates: $candidates, category: $category)';
}

/// Client untuk proxy AI (Apps Script) — hantar gambar base64, terima cadangan.
class AiAutofillService {
  AiAutofillService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<AiSuggestion> suggestFromImage(Uint8List imageBytes, {String mime = 'image/jpeg'}) async {
    final String body = jsonEncode(<String, String>{
      'image': base64Encode(imageBytes),
      'mime': mime,
      if (AppConfig.aiSharedToken.isNotEmpty) 'token': AppConfig.aiSharedToken,
    });

    http.Response resp;
    try {
      // text/plain mengelak preflight CORS bila app dibina untuk web.
      resp = await _client
          .post(
            Uri.parse(AppConfig.aiProxyUrl),
            headers: const <String, String>{'Content-Type': 'text/plain;charset=utf-8'},
            body: body,
          )
          .timeout(const Duration(seconds: 45));
    } on TimeoutException {
      throw AiAutofillException('timeout');
    } catch (_) {
      throw AiAutofillException('network');
    }

    if (resp.statusCode != 200) {
      throw AiAutofillException('HTTP ${resp.statusCode}');
    }
    return parseResponse(resp.body);
  }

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

    return AiSuggestion(
      name: name,
      candidates: cands.take(3).toList(growable: false),
      category: category,
      model: data['model'] as String?,
    );
  }
}
