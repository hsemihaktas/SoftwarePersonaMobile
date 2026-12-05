import 'package:cineshelf/models/show_model.dart';
import 'package:cineshelf/models/watchlist_entry.dart';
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
  Map<int, WatchlistEntry> _entries = {};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final savedEntries = await _storageService.loadWatchlistEntries();
    if (mounted) {
      setState(() => _entries = savedEntries);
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

  Future<void> _setShowStatus(
    int showId,
    WatchStatus status, {
    int? userRating,
  }) async {
    setState(() {
      final existing = _entries[showId];
      _entries[showId] = WatchlistEntry(
        showId: showId,
        status: status,
        userRating: status == WatchStatus.watched
            ? (userRating ?? existing?.userRating)
            : existing?.userRating,
      );
    });
    await _storageService.saveWatchlistEntries(_entries);
  }

  Future<void> _updateRating(int showId, int rating) async {
    final existing = _entries[showId];
    if (existing == null) return;
    setState(() {
      _entries[showId] = existing.copyWith(
        status: WatchStatus.watched,
        userRating: rating,
      );
    });
    await _storageService.saveWatchlistEntries(_entries);
  }

  Future<void> _removeEntry(int showId) async {
    setState(() => _entries.remove(showId));
    await _storageService.saveWatchlistEntries(_entries);
  }

  Future<void> _clearWatchlist() async {
    setState(() => _entries.clear());
    await _storageService.saveWatchlistEntries(_entries);
  }

  Future<void> _openDetail(Show show, String heroTag) async {
    await Navigator.pushNamed(
      context,
      ShowDetailScreen.routeName,
      arguments: ShowDetailArgs(
        show: show,
        heroTag: heroTag,
        initialEntry: _entries[show.id],
        onSetStatus: (status, {int? userRating}) =>
            _setShowStatus(show.id, status, userRating: userRating),
        onUpdateRating: (rating) => _updateRating(show.id, rating),
        onRemove: () => _removeEntry(show.id),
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
            entries: _entries,
            isLoading: _isLoading,
            errorMessage: _errorMessage,
            onRefresh: _loadShows,
            onOpenDetail: _openDetail,
          ),
          WatchlistScreen(
            allShows: _allShows,
            entries: _entries,
            onSetStatus: _setShowStatus,
            onUpdateRating: _updateRating,
            onRemove: _removeEntry,
            onClear: _clearWatchlist,
            onOpenDetail: _openDetail,
            onExploreTap: () => setState(() => _selectedIndex = 0),
          ),
          SettingsScreen(
            onToggleDarkMode: widget.onToggleDarkMode,
            watchlistCount: _entries.length,
            onClearWatchlist: _clearWatchlist,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: colors.isDark ? const Color(0xFF161616) : Colors.white,
          border: Border(top: BorderSide(color: colors.border, width: 0.8)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                _NavItem(
                  label: 'Keşfet',
                  icon: Icons.explore_outlined,
                  activeIcon: Icons.explore_rounded,
                  isSelected: _selectedIndex == 0,
                  colors: colors,
                  onTap: () => setState(() => _selectedIndex = 0),
                ),
                _NavItem(
                  label: 'Listem',
                  icon: Icons.bookmarks_outlined,
                  activeIcon: Icons.bookmarks_rounded,
                  badgeCount: _entries.length,
                  isSelected: _selectedIndex == 1,
                  colors: colors,
                  onTap: () => setState(() => _selectedIndex = 1),
                ),
                _NavItem(
                  label: 'Ayarlar',
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings_rounded,
                  isSelected: _selectedIndex == 2,
                  colors: colors,
                  onTap: () => setState(() => _selectedIndex = 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final int badgeCount;
  final bool isSelected;
  final AppColors colors;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.badgeCount = 0,
    required this.isSelected,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor =
        colors.isDark ? colors.accent : const Color(0xFF121212);
    final itemColor = isSelected ? activeColor : colors.textSecondary;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: isSelected ? 22 : 0,
              height: 3,
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                color: activeColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Badge(
              isLabelVisible: badgeCount > 0,
              backgroundColor: activeColor,
              textColor:
                  colors.isDark ? const Color(0xFF121212) : Colors.white,
              label: Text(
                '$badgeCount',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Icon(
                isSelected ? activeIcon : icon,
                size: 23,
                color: itemColor,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: itemColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
