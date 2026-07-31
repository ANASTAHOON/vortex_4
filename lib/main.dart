import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/home/home_screen.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isDarkMode = await StorageService().loadDarkMode();
  runApp(VortexNotesApp(initialDarkMode: isDarkMode));
}

class VortexNotesApp extends StatefulWidget {
  const VortexNotesApp({required this.initialDarkMode, super.key});
  final bool initialDarkMode;
  @override
  State<VortexNotesApp> createState() => _VortexNotesAppState();
}

class _VortexNotesAppState extends State<VortexNotesApp> {
  late bool _isDarkMode;
  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
  }

  Future<void> _changeTheme(bool value) async {
    setState(() => _isDarkMode = value);
    try {
      await StorageService().saveDarkMode(value);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Vortex Notes',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: HomeScreen(isDarkMode: _isDarkMode, onThemeChanged: _changeTheme),
      );
}
