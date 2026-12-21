import 'dart:convert';
import 'dart:typed_data';

import 'package:bagsense_app/config.dart';
import 'package:bagsense_app/services/ai_autofill_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AiAutofillService.parseResponse', () {
    test('parses ok response with candidates and valid category', () {
      final AiSuggestion s = AiAutofillService.parseResponse(
        '{"ok":true,"name":"Water Bottle","candidates":["Water Bottle","Mineral Water Bottle","Plastic Water Bottle"],"category":"Makanan/Minuman","model":"deepseek-flash"}',
      );
      expect(s.name, 'Water Bottle');
      expect(s.candidates, <String>['Water Bottle', 'Mineral Water Bottle', 'Plastic Water Bottle']);
      expect(s.category, 'Makanan/Minuman');
      expect(s.model, 'deepseek-flash');
    });

    test('prepends name when candidates missing or different', () {
      final AiSuggestion s = AiAutofillService.parseResponse(
        '{"ok":true,"name":"Smartphone","candidates":["Mobile Phone"],"category":"Elektronik"}',
      );
      expect(s.candidates.first, 'Smartphone');
      expect(s.candidates, contains('Mobile Phone'));
      expect(s.candidates.length, 2);
    });

    test('unknown category falls back to Lain-lain', () {
      final AiSuggestion s = AiAutofillService.parseResponse(
        '{"ok":true,"name":"Keys","candidates":[],"category":"Unknown"}',
      );
      expect(s.category, 'Lain-lain');
      expect(s.candidates, <String>['Keys']);
    });

    test('proxy error throws AiAutofillException', () {
      expect(
        () => AiAutofillService.parseResponse('{"ok":false,"error":"Token tidak sah"}'),
        throwsA(isA<AiAutofillException>()),
      );
    });
  });

  group('AiAutofillService.suggestFromImage', () {
    test('follows the Apps Script 302 redirect with a GET and parses the JSON', () async {
      final List<String> calls = <String>[];
      final MockClient client = MockClient((http.Request req) async {
        calls.add('${req.method} ${req.url.host}');
        if (req.method == 'POST' && req.url.host == Uri.parse(AppConfig.aiProxyUrl).host) {
          return http.Response('', 302,
              headers: <String, String>{'location': 'https://script.googleusercontent.com/macros/echo?x=1'});
        }
        if (req.method == 'GET' && req.url.host == 'script.googleusercontent.com') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'ok': true,
              'name': 'Water Bottle',
              'candidates': <String>['Water Bottle', 'Mineral Water Bottle'],
              'category': 'Makanan/Minuman',
            }),
            200,
          );
        }
        return http.Response('unexpected', 500);
      });

      final AiSuggestion s = await AiAutofillService(client: client)
          .suggestFromImage(Uint8List.fromList(<int>[1, 2, 3]));
      expect(s.name, 'Water Bottle');
      expect(s.category, 'Makanan/Minuman');
      expect(calls.length, 2);
      expect(calls[0], startsWith('POST '));
      expect(calls[1], startsWith('GET '));
    });
  });
}
