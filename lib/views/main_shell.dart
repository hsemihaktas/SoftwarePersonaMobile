import 'package:cineshelf/models/show_model.dart';
import 'package:cineshelf/services/api_service.dart';
import 'package:cineshelf/services/local_storage_service.dart';
import 'package:cineshelf/theme/app_colors.dart';
import 'package:cineshelf/views/home_screen.dart';
import 'package:cineshelf/views/settings_screen.dart';
import 'package:cineshelf/views/show_detail_screen.dart';
import 'package:cineshelf/views/watchlist_screen.dart';
import 'package:material_ui/material_ui.dart';

class MainShell extends StatefulWidget {
  final ValueChanged<bool> onToggleDarkMode;

  const MainShell({
    super.key,
    required this.onToggleDarkMode,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final ApiService _apiService = ApiService();
  final LocalStorageService _storageService = LocalStorageService();

  int _selectedIndex = 0;
  List<Show> _allShows = [];
  Set<int> _watchlistIds = {};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final savedIds = await _storageService.loadWatchlistIds();
    if (mounted) {
      setState(() => _watchlistIds = savedIds);
    }
    await _loadShows();
  }

  Future<void> _loadShows() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final shows = await _apiService.fetchShows();
      if (!mounted) return;
      setState(() {
        _allShows = shows;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Yapımlar yüklenirken bir hata oluştu.';
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleWatchlist(int showId) async {
    setState(() {
      if (_watchlistIds.contains(showId)) {
        _watchlistIds.remove(showId);
      } else {
        _watchlistIds.add(showId);
      }
    });
    await _storageService.saveWatchlistIds(_watchlistIds);
  }

  Future<void> _clearWatchlist() async {
    setState(() => _watchlistIds.clear());
    await _storageService.saveWatchlistIds(_watchlistIds);
  }

  Future<void> _openDetail(Show show, String heroTag) async {
    await Navigator.pushNamed(
      context,
      ShowDetailScreen.routeName,
      arguments: ShowDetailArgs(
        show: show,
        heroTag: heroTag,
        isInWatchlist: _watchlistIds.contains(show.id),
        onToggleWatchlist: () => _toggleWatchlist(show.id),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomeScreen(
            allShows: _allShows,
            watchlistIds: _watchlistIds,
            isLoading: _isLoading,
            errorMessage: _errorMessage,
            onRefresh: _loadShows,
            onOpenDetail: _openDetail,
          ),
          WatchlistScreen(
            allShows: _allShows,
            watchlistIds: _watchlistIds,
            onRemove: _toggleWatchlist,
            onClear: _clearWatchlist,
            onOpenDetail: _openDetail,
            onExploreTap: () => setState(() => _selectedIndex = 0),
          ),
          SettingsScreen(
            onToggleDarkMode: widget.onToggleDarkMode,
            watchlistCount: _watchlistIds.length,
            onClearWatchlist: _clearWatchlist,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.border, width: 0.8)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          backgroundColor: colors.surface,
          surfaceTintColor: Colors.transparent,
          indicatorColor: colors.isDark
              ? colors.accent.withValues(alpha: 0.18)
              : const Color(0xFF121212).withValues(alpha: 0.08),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore_rounded),
              label: 'Keşfet',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: _watchlistIds.isNotEmpty,
                label: Text('${_watchlistIds.length}'),
                child: const Icon(Icons.bookmarks_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: _watchlistIds.isNotEmpty,
                label: Text('${_watchlistIds.length}'),
                child: const Icon(Icons.bookmarks_rounded),
              ),
              label: 'Listem',
            ),
            const NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings_rounded),
              label: 'Ayarlar',
            ),
          ],
        ),
      ),
    );
  }
}
