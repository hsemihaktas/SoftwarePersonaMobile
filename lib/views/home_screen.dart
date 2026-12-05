import 'package:cineshelf/components/show_card_tile.dart';
import 'package:cineshelf/models/show_model.dart';
import 'package:cineshelf/services/api_service.dart';
import 'package:cineshelf/services/local_storage_service.dart';
import 'package:cineshelf/views/show_detail_screen.dart';
import 'package:cineshelf/views/watchlist_screen.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final LocalStorageService _storageService = LocalStorageService();
  final TextEditingController _searchController = TextEditingController();

  List<Show> _allShows = [];
  Set<int> _watchlistIds = {};
  String _searchQuery = '';
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
    } catch (e) {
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

  List<Show> get _visibleShows {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return _allShows.take(50).toList();
    }
    return _allShows
        .where(
          (show) =>
              show.name.toLowerCase().contains(query) ||
              show.genres.any((g) => g.toLowerCase().contains(query)),
        )
        .toList();
  }

  Future<void> _openDetail(Show show) async {
    await Navigator.pushNamed(
      context,
      ShowDetailScreen.routeName,
      arguments: ShowDetailArgs(
        show: show,
        isInWatchlist: _watchlistIds.contains(show.id),
        onToggleWatchlist: () => _toggleWatchlist(show.id),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openWatchlist() async {
    await Navigator.pushNamed(
      context,
      WatchlistScreen.routeName,
      arguments: WatchlistArgs(
        allShows: _allShows,
        watchlistIds: _watchlistIds,
        onRemove: _toggleWatchlist,
        onClear: _clearWatchlist,
        onOpenDetail: _openDetail,
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final shows = _visibleShows;
    final featuredShow =
        _searchQuery.trim().isEmpty && _allShows.isNotEmpty ? _allShows.first : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CineShelf',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Popüler yapımları keşfet, listeni oluştur.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: _openWatchlist,
                        tooltip: 'İzleme Listem',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        icon: const Icon(
                          Icons.bookmarks_outlined,
                          color: Color(0xFF111827),
                        ),
                      ),
                      if (_watchlistIds.isNotEmpty)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF111827),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${_watchlistIds.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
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
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Dizi veya tür ara...',
                    hintStyle: const TextStyle(
                      color: Color(0xFF9CA3AF),
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF6B7280),
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: Color(0xFF6B7280),
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: _buildBody(shows, featuredShow),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<Show> shows, Show? featuredShow) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: 44,
              color: Color(0xFF9CA3AF),
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF4B5563),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: _loadShows,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF111827),
                foregroundColor: Colors.white,
              ),
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    if (shows.isEmpty) {
      return const Center(
        child: Text(
          'Aramanla eşleşen yapım bulunamadı.',
          style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadShows,
      child: CustomScrollView(
        slivers: [
          if (featuredShow != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _FeaturedBanner(
                  show: featuredShow,
                  onTap: () => _openDetail(featuredShow),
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
                  return ShowCardTile(
                    show: show,
                    isInWatchlist: _watchlistIds.contains(show.id),
                    onTap: () => _openDetail(show),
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

class _FeaturedBanner extends StatelessWidget {
  final Show show;
  final VoidCallback onTap;

  const _FeaturedBanner({required this.show, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 124,
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Image.network(
              show.posterMedium,
              width: 90,
              height: 124,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(
                  width: 90,
                  height: 124,
                  child: Icon(Icons.movie_outlined, color: Colors.white54),
                );
              },
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBBF24),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'ÖNE ÇIKAN · ★ ${show.rating.toStringAsFixed(1)}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      show.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${show.genres.take(2).join(' · ')} · ${show.year}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFD1D5DB),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(
                Icons.chevron_right_rounded,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
