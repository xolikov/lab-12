import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.onTap,
  });

  final Person person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isFav = context.select<FavouritesCubit, bool>(
      (cubit) => cubit.state.uuids.contains(person.uuid),
    );

    return ListTile(
      onTap: onTap,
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
      subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
      trailing: IconButton(
        icon: Icon(
          isFav ? Icons.star : Icons.star_border,
          color: isFav ? Colors.amber : null,
        ),
        onPressed: () => context.read<FavouritesCubit>().toggle(person),
      ),
    );
  }
}
