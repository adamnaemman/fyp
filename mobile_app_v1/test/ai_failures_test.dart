import 'dart:io';
import 'dart:typed_data';

import 'package:bagsense_app/services/ai_autofill_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('AI reliability — parse', () {
    test('confidence is parsed; low confidence flag works; missing confidence is null', () {
      final AiSuggestion low = AiAutofillService.parseResponse(
        '{"ok":true,"name":"Bottle","candidates":["Bottle"],"category":"Makanan/Minuman","confidence":0.2}',
      );
      expect(low.confidence, 0.2);
      expect(low.lowConfidence, isTrue);

      final AiSuggestion high = AiAutofillService.parseResponse(
        '{"ok":true,"name":"Bottle","candidates":["Bottle"],"category":"Makanan/Minuman","confidence":0.92}',
      );
      expect(high.lowConfidence, isFalse);

      final AiSuggestion none = AiAutofillService.parseResponse(
        '{"ok":true,"name":"Bottle","candidates":["Bottle"],"category":"Makanan/Minuman"}',
      );
      expect(none.confidence, isNull);
      expect(none.lowConfidence, isFalse);
    });

    test('never returns more than 3 name candidates and always one of the 6 categories', () {
      final AiSuggestion s = AiAutofillService.parseResponse(
        '{"ok":true,"name":"Charger","candidates":["Charger","Adaptor","Cable","Power bank","USB"],"category":"elektronik"}',
      );
      expect(s.candidates.length, 3);
      expect(s.category, 'Elektronik');
      expect(kAiCategories, contains(s.category));
    });

    test('bad JSON and empty name throw AiAutofillException', () {
      expect(() => AiAutofillService.parseResponse('<html>oops</html>'), throwsA(isA<AiAutofillException>()));
      expect(
        () => AiAutofillService.parseResponse('{"ok":true,"name":"","category":"Elektronik"}'),
        throwsA(isA<AiAutofillException>()),
      );
    });
  });

  group('AI reliability — network', () {
    Future<String> codeOf(AiAutofillService svc) async {
      try {
        await svc.suggestFromImage(Uint8List.fromList(<int>[1, 2, 3]));
        return 'ok';
      } on AiAutofillException catch (e) {
        return e.message;
      }
    }

    test('timeout → "timeout"', () async {
      final MockClient client = MockClient((http.Request req) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response('{}', 200);
      });
      final AiAutofillService svc = AiAutofillService(client: client, timeout: const Duration(milliseconds: 30));
      expect(await codeOf(svc), 'timeout');
    });

    test('offline (socket error) → "network"', () async {
      final MockClient client = MockClient((http.Request req) async {
        throw const SocketException('no internet');
      });
      final AiAutofillService svc = AiAutofillService(client: client);
      expect(await codeOf(svc), 'network');
    });

    test('HTTP 500 → "HTTP 500"', () async {
      final MockClient client = MockClient((http.Request req) async => http.Response('err', 500));
      final AiAutofillService svc = AiAutofillService(client: client);
      expect(await codeOf(svc), contains('500'));
    });

    test('bad JSON body → "bad_json"', () async {
      final MockClient client = MockClient((http.Request req) async => http.Response('not json', 200));
      final AiAutofillService svc = AiAutofillService(client: client);
      expect(await codeOf(svc), 'bad_json');
    });
  });
}
