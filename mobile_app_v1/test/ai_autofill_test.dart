import 'package:bagsense_app/services/ai_autofill_service.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
