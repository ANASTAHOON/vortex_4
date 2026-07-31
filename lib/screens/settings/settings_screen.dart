import 'package:flutter/material.dart';
import '../../dialogs/delete_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    required this.isDarkMode,
    required this.noteCount,
    required this.onThemeChanged,
    required this.onClearAll,
    super.key,
  });
  final bool isDarkMode;
  final int noteCount;
  final ValueChanged<bool> onThemeChanged;
  final Future<void> Function() onClearAll;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Settings')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'PREFERENCES',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    letterSpacing: 1.1,
                  ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    value: isDarkMode,
                    onChanged: onThemeChanged,
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: const Text('Dark mode'),
                    subtitle: const Text('Use a darker app appearance'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'YOUR NOTES',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    letterSpacing: 1.1,
                  ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.notes_rounded),
                title: const Text('Total notes'),
                trailing: Text(
                  '$noteCount',
                  style: Theme.of(
                    context,
                  )
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.delete_sweep_outlined,
                  color: Color(0xFFEF4444),
                ),
                title: const Text('Clear all notes'),
                subtitle: const Text('Permanently remove every note'),
                onTap: () async {
                  if (await showDeleteDialog(context,
                          title: 'Clear all notes?') &&
                      context.mounted) {
                    await onClearAll();
                  }
                },
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'ABOUT',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    letterSpacing: 1.1,
                  ),
            ),
            const SizedBox(height: 10),
            Card(
              child: const ListTile(
                leading: Icon(Icons.info_outline_rounded),
                title: Text('Vortex Notes'),
                subtitle:
                    Text('Version 1.0.0\nBuilt with Flutter and Material 3'),
              ),
            ),
          ],
        ),
      );
}
