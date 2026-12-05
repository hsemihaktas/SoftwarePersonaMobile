import 'package:cineshelf/components/featured_carousel.dart';
import 'package:cineshelf/components/show_card_tile.dart';
import 'package:cineshelf/models/show_model.dart';
import 'package:cineshelf/models/watchlist_entry.dart';
import 'package:cineshelf/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

enum _SortOption {
  highestRated('En Yüksek Puan', Icons.star_rounded),
  newest('En Yeni', Icons.calendar_today_rounded),
  alphabetical('A – Z', Icons.sort_by_alpha_rounded);

  final String label;
  final IconData icon;

  const _SortOption(this.label, this.icon);
}

class HomeScreen extends StatefulWidget {
  final List<Show> allShows;
  final Map<int, WatchlistEntry> entries;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function() onRefresh;
  final Future<void> Function(Show show, String heroTag) onOpenDetail;

  const HomeScreen({
    super.key,
    required this.allShows,
    required this.entries,
    required this.isLoading,
    required this.errorMessage,
    required this.onRefresh,
    required this.onOpenDetail,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _genres = [
    'Tümü',
    'Drama',
    'Crime',
    'Science-Fiction',
    'Thriller',
    'Comedy',
    'Action',
  ];

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedGenre = 'Tümü';
  _SortOption _sortOption = _SortOption.highestRated;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasSheetFilter =>
      _selectedGenre != 'Tümü' || _sortOption != _SortOption.highestRated;

  bool get _hasAnyFilter =>
      _searchQuery.trim().isNotEmpty || _hasSheetFilter;

  List<Show> get _visibleShows {
    final query = _searchQuery.trim().toLowerCase();

    final filtered = widget.allShows.where((show) {
      final matchesGenre =
          _selectedGenre == 'Tümü' || show.genres.contains(_selectedGenre);
      final matchesQuery = query.isEmpty ||
          show.name.toLowerCase().contains(query) ||
          show.genres.any((g) => g.toLowerCase().contains(query));
      return matchesGenre && matchesQuery;
    }).toList();

    switch (_sortOption) {
      case _SortOption.highestRated:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
      case _SortOption.newest:
        filtered.sort((a, b) => b.premiered.compareTo(a.premiered));
      case _SortOption.alphabetical:
        filtered.sort((a, b) => a.name.compareTo(b.name));
    }

    if (!_hasAnyFilter) {
      return filtered.take(50).toList();
    }
    return filtered;
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedGenre = 'Tümü';
      _sortOption = _SortOption.highestRated;
    });
  }

  Future<void> _openFilterSheet() async {
    var tempGenre = _selectedGenre;
    var tempSort = _sortOption;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final colors = AppColors.of(sheetContext);

            return Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filtrele ve Sırala',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              tempGenre = 'Tümü';
                              tempSort = _SortOption.highestRated;
                            });
                          },
                          child: Text(
                            'Sıfırla',
                            style: TextStyle(color: colors.textSecondary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'TÜR',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: colors.textSecondary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _genres.map((genre) {
                        final isSelected = tempGenre == genre;
                        return GestureDetector(
                          onTap: () => setSheetState(() => tempGenre = genre),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (colors.isDark
                                      ? colors.accent
                                      : colors.primaryButtonBg)
                                  : colors.surfaceVariant,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.transparent
                                    : colors.border,
                              ),
                            ),
                            child: Text(
                              genre,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? (colors.isDark
                                        ? const Color(0xFF121212)
                                        : colors.primaryButtonFg)
                                    : colors.textPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'SIRALAMA',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: colors.textSecondary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._SortOption.values.map((option) {
                      final isSelected = tempSort == option;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Material(
                          color: isSelected
                              ? (colors.isDark
                                  ? colors.accent.withValues(alpha: 0.16)
                                  : colors.surfaceVariant)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            dense: true,
                            onTap: () =>
                                setSheetState(() => tempSort = option),
                            leading: Icon(
                              option.icon,
                              size: 20,
                              color: isSelected
                                  ? (colors.isDark
                                      ? colors.accent
                                      : colors.textPrimary)
                                  : colors.textSecondary,
                            ),
                            title: Text(
                              option.label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: colors.textPrimary,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_rounded,
                                    size: 20,
                                    color: colors.isDark
                                        ? colors.accent
                                        : colors.textPrimary,
                                  )
                                : null,
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedGenre = tempGenre;
                            _sortOption = tempSort;
                          });
                          Navigator.pop(sheetContext);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primaryButtonBg,
                          foregroundColor: colors.primaryButtonFg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Uygula',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final shows = _visibleShows;
    final featuredShows = !_hasAnyFilter
        ? widget.allShows.take(5).toList()
        : const <Show>[];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CineShelf',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Popüler yapımları keşfet, listeni oluştur.',
                      style:
                          TextStyle(fontSize: 13, color: colors.textSecondary),
                    ),
                  ],
                ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      onPressed: _openFilterSheet,
                      tooltip: 'Filtrele ve Sırala',
                      style: IconButton.styleFrom(
                        backgroundColor: colors.surface,
                        side: BorderSide(color: colors.border),
                      ),
                      icon: Icon(
                        Icons.tune_rounded,
                        color: colors.textPrimary,
                      ),
                    ),
                    if (_hasSheetFilter)
                      Positioned(
                        right: 2,
                        top: 2,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: colors.accent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.background,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                style: TextStyle(color: colors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Dizi veya tür ara...',
                  hintStyle: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 14,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: colors.textSecondary,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: colors.textSecondary,
                          ),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            if (_hasSheetFilter) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 13,
                          color: colors.accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          [
                            if (_selectedGenre != 'Tümü') _selectedGenre,
                            if (_sortOption != _SortOption.highestRated)
                              _sortOption.label,
                          ].join(' · '),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () => setState(() {
                            _selectedGenre = 'Tümü';
                            _sortOption = _SortOption.highestRated;
                          }),
                          child: Icon(
                            Icons.close_rounded,
                            size: 15,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Expanded(
              child: _buildBody(shows, featuredShows, colors),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    List<Show> shows,
    List<Show> featuredShows,
    AppColors colors,
  ) {
    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded, size: 44, color: colors.textSecondary),
            const SizedBox(height: 12),
            Text(
              widget.errorMessage!,
              style: TextStyle(fontSize: 14, color: colors.textSecondary),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: widget.onRefresh,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primaryButtonBg,
                foregroundColor: colors.primaryButtonFg,
              ),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    if (shows.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 42,
              color: colors.textSecondary,
            ),
            const SizedBox(height: 10),
            Text(
              'Seçilen filtreyle eşleşen yapım bulunamadı.',
              style: TextStyle(fontSize: 14, color: colors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _resetFilters,
              child: Text(
                'Filtreleri Sıfırla',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colors.isDark ? colors.accent : colors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: CustomScrollView(
        slivers: [
          if (featuredShows.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: FeaturedCarousel(
                  shows: featuredShows,
                  onTapShow: widget.onOpenDetail,
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.only(bottom: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.66,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final show = shows[index];
                  final heroTag = 'grid-show-${show.id}';
                  return ShowCardTile(
                    show: show,
                    heroTag: heroTag,
                    watchStatus: widget.entries[show.id]?.status,
                    onTap: () => widget.onOpenDetail(show, heroTag),
                  );
                },
                childCount: shows.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
