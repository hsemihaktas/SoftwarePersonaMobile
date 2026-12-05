import 'package:cineshelf/views/home_screen.dart';
import 'package:cineshelf/views/show_detail_screen.dart';
import 'package:cineshelf/views/watchlist_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CineShelfApp());
}

class CineShelfApp extends StatelessWidget {
  const CineShelfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineShelf',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF111827),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (_) => const HomeScreen(),
              settings: settings,
            );
          case ShowDetailScreen.routeName:
            final args = settings.arguments as ShowDetailArgs;
            return MaterialPageRoute(
              builder: (_) => ShowDetailScreen(args: args),
              settings: settings,
            );
          case WatchlistScreen.routeName:
            final args = settings.arguments as WatchlistArgs;
            return MaterialPageRoute(
              builder: (_) => WatchlistScreen(args: args),
              settings: settings,
            );
          default:
            return MaterialPageRoute(
              builder: (_) => const HomeScreen(),
              settings: settings,
            );
        }
      },
    );
  }
}
