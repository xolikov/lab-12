import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({super.key, required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final isFav = context.select<FavouritesCubit, bool>(
      (cubit) => cubit.state.uuids.contains(person.uuid),
    );
    final bday = person.birthday;
    final formattedDate =
        '${bday.year}-${bday.month.toString().padLeft(2, '0')}-${bday.day.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: Text(person.fullName),
        actions: [
          IconButton(
            icon: Icon(
              isFav ? Icons.star : Icons.star_border,
              color: isFav ? Colors.amber : null,
            ),
            onPressed: () => context.read<FavouritesCubit>().toggle(person),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                person.picture,
                width: 160,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(
                  width: 160,
                  height: 160,
                  child: Icon(Icons.person, size: 80),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            person.fullName,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Email'),
            subtitle: Text(person.email),
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: const Text('Phone'),
            subtitle: Text(person.phone),
          ),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: const Text('Address'),
            subtitle: Text(
              '${person.city}, ${person.country} ${person.postcode} (${person.nat})',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.cake),
            title: const Text('Birthday'),
            subtitle: Text('$formattedDate (Age ${person.age})'),
          ),
          ListTile(
            leading: const Icon(Icons.map),
            title: const Text('Coordinates'),
            subtitle: Text('${person.latitude}, ${person.longitude}'),
          ),
          if (person.idValue != null)
            ListTile(
              leading: const Icon(Icons.badge),
              title: const Text('ID'),
              subtitle: Text(person.idValue!),
            ),
        ],
      ),
    );
  }
}
