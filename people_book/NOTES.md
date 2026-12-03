# Lab Notes — People Book

## Inline Questions

### Part 1 — Setup & First Request
1. **Seed vs no seed:** With `seed=lab12`, running `peek.dart` twice returns the exact same three people. Without `seed`, every request returns a different random set. A seed is required for paging (`page=2` belongs to `page=1` only under the same seed) and for deterministic tests.
2. **In `people.json`:**
   - Nested two levels deep: `location.coordinates.latitude` (or `name.first`, `dob.age`).
   - Number sent as a string: `location.coordinates.latitude` / `longitude` (and sometimes `location.postcode`).
   - Unique id: `login.uuid`.
3. **`postcode` types with `nat=us,gb,nl`:** `int` (for US) and `String` (for GB and NL). Using `.toString()` handles both safely.
4. **`gender=female` with a seed:** Yes, the filter is respected together with the seed—all returned users are female.
5. **No `total` in `info`:** You cannot compute a total page count or disable "Load more" based on `total`; the app simply requests `page + 1` on demand.

### Part 2 — Models & API
1. **`coordinates.latitude` as `"-69.8246"`:** Casting with `as double` throws a runtime `TypeError` (`String` is not a subtype of `double`). The right call is `double.parse(coordinates['latitude'].toString())`.
2. **Ignoring unused keys (`login.password`, hashes):** Ignoring keys you do not need keeps the model focused, avoids storing sensitive or unnecessary fields, and prevents breaking if unrelated API fields change.

### Part 3 — Cubit
1. **Retry vs pull-to-refresh:** Retry keeps the same seed because the user wants to reload the failed list they were trying to view. Pull-to-refresh generates a new seed because the user explicitly asked for fresh people.
2. **No second request for details:** `randomuser.me` already returns every field for each person in the list response, whereas Lab 11's list endpoint returned summaries and required a per-item request for full details.

### Part 4 — `shared_preferences`
1. **Belongs in `shared_preferences` or not:**
   - Theme: **Yes** — small boolean preference.
   - Login token: **No** — `shared_preferences` is unencrypted; tokens belong in secure storage.
   - 500 favourite people: **No** — large structured list that needs querying/sorting; belongs in SQLite.
   - Last seed: **Yes** — single small string value.
2. **Misspelled key in one getter:** The compiler does not complain because keys are plain strings. The getter returns `null` (falling back to the default), so the user's saved setting appears to be ignored.
3. **Storage format & keys:** On Android, `shared_preferences` stores values in an XML file (`shared_prefs/FlutterSharedPreferences.xml`) with keys prefixed by `flutter.` (e.g. `flutter.dark_mode`).
4. **Uninstall and reinstall:** All saved preferences are deleted when the app is uninstalled, so the app starts with defaults again.

### Part 5 — SQLite
1. **String interpolation vs `whereArgs` for `O'Brien`:** Interpolating `O'Brien` directly into SQL breaks the query syntax with an unescaped single quote (`SQLiteException` / syntax error) and opens SQL injection. `whereArgs` binds the value as data via `?`, so quotes and special characters are handled safely.
2. **`no such column` after T16:** `onCreate` only runs when the database file does not exist yet, so existing installs still have the old schema. Two fixes: (a) increment `version` and add `ALTER TABLE` in `onUpgrade`, or (b) uninstall/reinstall the app. Only `onUpgrade` is acceptable for real users because reinstalling wipes their data.
3. **Why store the whole person instead of just `uuid`:** `randomuser.me` cannot look up a single person by `uuid` and the favourites screen must work offline without network access.
4. **`SELECT nat, COUNT(*) FROM favourites GROUP BY nat`:** Returns each nationality code alongside the number of favourited people for that nationality.

---

## Checkpoint Questions

1. **Trace one person from HTTP response to favourites row and back after an offline restart:**
   - Raw HTTP body (`String`) in `PeopleApi._get` (`lib/data/people_api.dart`)
   - Decoded JSON (`Map<String, dynamic>`) in `PeopleApi._get` -> `PeoplePage.fromJson` (`lib/models/people_page.dart`)
   - `Person` object (`Person.fromJson` in `lib/models/person.dart`) -> `PeopleLoaded` state (`lib/cubit/people_cubit.dart`)
   - Database row (`Map<String, Object?>` via `Person.toMap()` in `lib/models/person.dart`) inserted in `FavouritesDb.add` (`lib/data/favourites_db.dart`)
   - After offline restart: `FavouritesDb.all()` queries SQLite rows (`Map<String, Object?>`) -> `Person.fromMap` (`lib/models/person.dart`) -> `FavouritesState` (`lib/cubit/favourites_cubit.dart`) -> rendered by `FavouritesScreen` (`lib/screens/favourites_screen.dart`).
2. **Three data stores:**
   - **Network (`randomuser.me`):** Fresh generated people; does not belong in `shared_preferences` (too large/structured) or SQLite (read-only remote source, not user-saved favourites).
   - **`shared_preferences`:** Small key-value settings (`dark_mode`, `page_size`, `nationalities`, `seed`); does not belong in the network (API is read-only) or SQLite (unnecessary table/queries for 4 simple values).
   - **SQLite:** Favourites list with notes; does not belong in `shared_preferences` (needs structured queries, search, count, sorting) or network (API cannot store user data).
3. **`seed` and `page`:** `seed` fixes the deterministic sequence of generated users, and `page` selects the slice within that sequence. Saving `seed` ensures the app loads the same list across restarts and pages consistently.
4. **`onCreate` vs `onUpgrade`:** `onCreate` runs once when the database file is first created. `onUpgrade` runs when the opened `version` is higher than the existing database version. Reinstalling the app to fix a schema change deletes all user favourites and notes.
5. **`?` arguments and constant keys:** Passing values through `?` (`whereArgs`) prevents SQL syntax errors and SQL injection. Defining preference keys as constants prevents silent mismatches where a typo reads `null` from a different key than the one written.
