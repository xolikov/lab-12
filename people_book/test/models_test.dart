import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('parses fixture with three people, string postcode and double coordinates', () {
    final raw = File('test/fixtures/people.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final page = PeoplePage.fromJson(json);

    expect(page.people, hasLength(3));
    expect(page.seed, 'lab12');
    expect(page.page, 1);
    expect(page.people.first.postcode, isA<String>());
    expect(page.people.first.latitude, isA<double>());
    expect(page.people.first.longitude, isA<double>());
  });

  test('parses hand-written map with int postcode and null id.value', () {
    final map = <String, dynamic>{
      'name': {'first': 'Ada', 'last': 'Lovelace'},
      'location': {
        'city': 'London',
        'country': 'United Kingdom',
        'postcode': 12345,
        'coordinates': {'latitude': '51.5074', 'longitude': '-0.1278'},
      },
      'email': 'ada@example.com',
      'login': {'uuid': 'uuid-ada'},
      'dob': {'date': '1815-12-10T00:00:00.000Z', 'age': 36},
      'phone': '123-456',
      'id': {'name': 'NIN', 'value': null},
      'picture': {
        'thumbnail': 'https://example.com/t.jpg',
        'large': 'https://example.com/l.jpg',
      },
      'nat': 'GB',
    };

    final person = Person.fromJson(map);
    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, 51.5074);
  });
}
