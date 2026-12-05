import 'package:cineshelf/services/local_storage_service.dart';
import 'package:cineshelf/views/main_shell.dart';
import 'package:cineshelf/views/show_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CineShelfApp());
}

class CineShelfApp extends StatefulWidget {
  const CineShelfApp({super.key});

  @override
  State<CineShelfApp> createState() => _CineShelfAppState();
}

class _CineShelfAppState extends State<CineShelfApp> {
  final LocalStorageService _storageService = LocalStorageService();
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final savedDark = await _storageService.loadDarkMode();
    if (mounted) {
      setState(() => _isDarkMode = savedDark);
    }
  }

  Future<void> _toggleTheme(bool isDark) async {
    setState(() => _isDarkMode = isDark);
    await _storageService.saveDarkMode(isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineShelf',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF121212),
          onPrimary: Colors.white,
          secondary: Color(0xFFFBBF24),
          surface: Colors.white,
          onSurface: Color(0xFF121212),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFF3F3F3),
          onPrimary: Color(0xFF121212),
          secondary: Color(0xFFFBBF24),
          surface: Color(0xFF1E1E1E),
          onSurface: Color(0xFFF3F3F3),
        ),
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (_) => MainShell(onToggleDarkMode: _toggleTheme),
              settings: settings,
            );
          case ShowDetailScreen.routeName:
            final args = settings.arguments as ShowDetailArgs;
            return MaterialPageRoute(
              builder: (_) => ShowDetailScreen(args: args),
              settings: settings,
            );
          default:
            return MaterialPageRoute(
              builder: (_) => MainShell(onToggleDarkMode: _toggleTheme),
              settings: settings,
            );
        }
      },
    );
  }
}
