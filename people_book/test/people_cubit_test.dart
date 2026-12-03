import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  blocTest<PeopleCubit, PeopleState>(
    'load() emits [PeopleLoading, PeopleLoaded]',
    build: () {
      final fixture = File('test/fixtures/people.json').readAsStringSync();
      final client = MockClient(
        (_) async => http.Response.bytes(utf8.encode(fixture), 200),
      );
      return PeopleCubit(PeopleApi(client: client));
    },
    act: (cubit) => cubit.load(seed: 'lab12'),
    expect: () => [isA<PeopleLoading>(), isA<PeopleLoaded>()],
  );
}
