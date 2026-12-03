import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Person _samplePerson(String uuid, String firstName) => Person(
      uuid: uuid,
      firstName: firstName,
      lastName: 'Tester',
      email: '$firstName@example.com',
      phone: '555-0100',
      city: 'London',
      country: 'UK',
      postcode: 'SW1A',
      nat: 'GB',
      age: 30,
      thumbnail: 'https://example.com/t.jpg',
      picture: 'https://example.com/p.jpg',
      birthday: DateTime(1996, 1, 1),
      latitude: 51.5,
      longitude: -0.1,
    );

void main() {
  sqfliteFfiInit();

  late FavouritesDb db;

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('all() returns newest first and duplicate add keeps count at 2', () async {
    final p1 = _samplePerson('u1', 'Alice');
    final p2 = _samplePerson('u2', 'Bob');

    await db.add(p1, savedAt: 1000);
    await db.add(p2, savedAt: 2000);

    final list = await db.all();
    expect(list.map((p) => p.uuid).toList(), ['u2', 'u1']);

    await db.add(p1, savedAt: 3000);
    expect(await db.count(), 2);
  });

  test('isFavourite is false after remove', () async {
    final p1 = _samplePerson('u1', 'Alice');
    await db.add(p1);
    expect(await db.isFavourite('u1'), true);

    await db.remove('u1');
    expect(await db.isFavourite('u1'), false);
  });
}
