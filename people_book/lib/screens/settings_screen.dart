import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _natOptions = ['US', 'GB', 'FR', 'DE', 'NL', 'ES', 'AU', 'CA'];
  static const _pageSizes = [10, 20, 50];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                value: settings.darkMode,
                onChanged: (value) =>
                    context.read<SettingsCubit>().setDarkMode(value),
              ),
              const SizedBox(height: 16),
              Text(
                'People per page',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _pageSizes.map((size) {
                  return ChoiceChip(
                    label: Text('$size'),
                    selected: settings.pageSize == size,
                    onSelected: (_) async {
                      await context.read<SettingsCubit>().setPageSize(size);
                      if (context.mounted) {
                        context.read<PeopleCubit>().load();
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Text(
                'Nationalities',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _natOptions.map((code) {
                  return FilterChip(
                    label: Text(code),
                    selected: settings.nationalities.contains(code),
                    onSelected: (_) async {
                      await context
                          .read<SettingsCubit>()
                          .toggleNationality(code);
                      if (context.mounted) {
                        context.read<PeopleCubit>().load();
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              OutlinedButton(
                onPressed: () async {
                  await context.read<SettingsCubit>().reset();
                  if (context.mounted) {
                    context.read<PeopleCubit>().load();
                  }
                },
                child: const Text('Reset'),
              ),
            ],
          );
        },
      ),
    );
  }
}
