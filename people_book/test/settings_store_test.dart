import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('empty store gives defaults', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = SettingsStore(prefs);

    expect(store.darkMode, false);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);
  });

  test('persists pageSize and nationalities across store instances', () async {
    final prefs1 = await SharedPreferences.getInstance();
    final store1 = SettingsStore(prefs1);
    await store1.setPageSize(50);
    await store1.setNationalities(['US', 'GB']);

    final prefs2 = await SharedPreferences.getInstance();
    final store2 = SettingsStore(prefs2);
    expect(store2.pageSize, 50);
    expect(store2.nationalities, ['US', 'GB']);
  });
}
