import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

class AssistantRelayException implements Exception {
  AssistantRelayException(this.code);

  /// `timeout` | `network` | `bad_json` | `HTTP 500` | `proxy: ...`
  final String code;

  @override
  String toString() => code;
}

/// Talks to the Apps Script relay (`action: 'chat'`). The phone runs the
/// tools and sends only the needed context — never coordinates.
class AssistantRelay {
  AssistantRelay({http.Client? client, this.timeout = const Duration(seconds: 30)})
      : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  Future<String> chat({
    required String question,
    required Map<String, dynamic> context,
    required String lang,
  }) async {
    final String body = jsonEncode(<String, dynamic>{
      'action': 'chat',
      'question': question,
      'context': context,
      'lang': lang,
      if (AppConfig.aiSharedToken.isNotEmpty) 'token': AppConfig.aiSharedToken,
    });

    try {
      final http.Request req = http.Request('POST', Uri.parse(AppConfig.aiProxyUrl))
        ..followRedirects = false
        ..headers['Content-Type'] = 'text/plain;charset=utf-8'
        ..body = body;
      final http.StreamedResponse first = await _client.send(req).timeout(timeout);

      http.Response resp;
      if (first.statusCode == 301 || first.statusCode == 302 || first.statusCode == 303 || first.statusCode == 307 || first.statusCode == 308) {
        final String? loc = first.headers['location'];
        await first.stream.drain<void>();
        if (loc == null || loc.isEmpty) throw AssistantRelayException('bad_json');
        resp = await _client.get(Uri.parse(loc)).timeout(timeout);
      } else {
        final String text = await first.stream.bytesToString();
        resp = http.Response(text, first.statusCode);
      }
      if (resp.statusCode != 200) {
        throw AssistantRelayException('HTTP ${resp.statusCode}');
      }
      return parseReply(resp.body);
    } on TimeoutException {
      throw AssistantRelayException('timeout');
    } on AssistantRelayException {
      rethrow;
    } catch (_) {
      throw AssistantRelayException('network');
    }
  }

  /// `{ "ok": true, "reply": "..." }` — anything else is an error.
  static String parseReply(String body) {
    dynamic data;
    try {
      data = jsonDecode(body);
    } catch (_) {
      throw AssistantRelayException('bad_json');
    }
    if (data is! Map<String, dynamic>) throw AssistantRelayException('bad_json');
    if (data['ok'] != true) {
      throw AssistantRelayException('proxy: ${data['error'] ?? 'unknown'}');
    }
    final String reply = (data['reply'] as String? ?? '').trim();
    if (reply.isEmpty) throw AssistantRelayException('bad_json');
    return reply;
  }
}
