import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tanampedia/core/network/api_client.dart';
import 'package:tanampedia/core/network/api_exception.dart';

ApiClient _clientReturning(String body) {
  return ApiClient(client: MockClient((_) async => http.Response(body, 200)));
}

void main() {
  group('ApiClient', () {
    test('getJsonList returns a bare JSON array response', () async {
      final result = await _clientReturning(
        '[{"username":"a"},{"username":"b"}]',
      ).getJsonList('/api/auth/profiles/');

      expect(result, hasLength(2));
    });

    test('getJson returns a JSON object response', () async {
      final result = await _clientReturning('{"status":true}').getJson('/x/');

      expect(result['status'], isTrue);
    });

    test('getJson rejects an array response', () {
      expect(
        _clientReturning('[]').getJson('/x/'),
        throwsA(isA<ApiException>()),
      );
    });

    test('getJsonList rejects an object response', () {
      expect(
        _clientReturning('{}').getJsonList('/x/'),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
