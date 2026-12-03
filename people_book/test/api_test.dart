import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  test('throws ApiException when status 200 contains error key', () async {
    final client = MockClient(
      (_) async => http.Response('{"error": "down"}', 200),
    );
    final api = PeopleApi(client: client);

    expect(
      () => api.getPeople(seed: 'lab12'),
      throwsA(isA<ApiException>()),
    );
  });
}
