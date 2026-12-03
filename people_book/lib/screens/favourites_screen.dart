import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  Future<void> _editNote(BuildContext context, Person person) async {
    final controller = TextEditingController(text: person.note ?? '');
    final saved = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Note for ${person.firstName}'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Write a short note'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != null && context.mounted) {
      await context.read<FavouritesCubit>().updateNote(person.uuid, saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<FavouritesCubit, FavouritesState>(
          builder: (context, state) =>
              Text('Favourites (${state.uuids.length})'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by first or last name',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) =>
                  context.read<FavouritesCubit>().search(value),
            ),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, state) {
                if (state.people.isEmpty) {
                  return const Center(child: Text('No favourites yet'));
                }
                return ListView.builder(
                  itemCount: state.people.length,
                  itemBuilder: (context, index) {
                    final person = state.people[index];
                    return Dismissible(
                      key: ValueKey(person.uuid),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) =>
                          context.read<FavouritesCubit>().remove(person.uuid),
                      child: ListTile(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PersonDetailsScreen(person: person),
                          ),
                        ),
                        leading: ClipOval(
                          child: Image.network(
                            person.thumbnail,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const CircleAvatar(
                              radius: 24,
                              child: Icon(Icons.person),
                            ),
                          ),
                        ),
                        title: Text(person.fullName),
                        subtitle: Text(
                          person.note?.isNotEmpty == true
                              ? '${person.city}, ${person.country} · ${person.note}'
                              : '${person.city}, ${person.country} · ${person.nat}',
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            person.note?.isNotEmpty == true
                                ? Icons.note
                                : Icons.note_add_outlined,
                          ),
                          onPressed: () => _editNote(context, person),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
