import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';

class FavouritesState {
  const FavouritesState({
    required this.people,
    required this.uuids,
    this.query = '',
  });

  final List<Person> people;
  final Set<String> uuids;
  final String query;
}

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db)
      : super(const FavouritesState(people: [], uuids: {}));

  final FavouritesDb _db;

  Future<void> load([String? query]) async {
    final q = query ?? state.query;
    final all = await _db.all();
    final uuids = all.map((p) => p.uuid).toSet();
    final filtered = q.trim().isEmpty ? all : await _db.search(q.trim());
    if (!isClosed) {
      emit(FavouritesState(people: filtered, uuids: uuids, query: q));
    }
  }

  Future<void> toggle(Person person) async {
    if (state.uuids.contains(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    await _db.remove(uuid);
    await load();
  }

  Future<void> search(String query) => load(query);

  Future<void> updateNote(String uuid, String note) async {
    await _db.updateNote(uuid, note);
    await load();
  }
}
