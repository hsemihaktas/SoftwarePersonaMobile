import 'package:cineshelf/components/featured_carousel.dart';
import 'package:cineshelf/components/show_card_tile.dart';
import 'package:cineshelf/models/show_model.dart';
import 'package:cineshelf/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatefulWidget {
  final List<Show> allShows;
  final Set<int> watchlistIds;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function() onRefresh;
  final Future<void> Function(Show show, String heroTag) onOpenDetail;

  const HomeScreen({
    super.key,
    required this.allShows,
    required this.watchlistIds,
    required this.isLoading,
    required this.errorMessage,
    required this.onRefresh,
    required this.onOpenDetail,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Show> get _visibleShows {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return widget.allShows.take(50).toList();
    }
    return widget.allShows
        .where(
          (show) =>
              show.name.toLowerCase().contains(query) ||
              show.genres.any((g) => g.toLowerCase().contains(query)),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final titleColor = colors.textPrimary;
    final subtitleColor = colors.textSecondary;
    final searchFill = colors.surfaceVariant;

    final shows = _visibleShows;
    final featuredShows = _searchQuery.trim().isEmpty
        ? widget.allShows.take(5).toList()
        : const <Show>[];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CineShelf',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: titleColor,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Popüler yapımları keşfet, listeni oluştur.',
              style: TextStyle(fontSize: 13, color: subtitleColor),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: searchFill,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                style: TextStyle(color: titleColor),
                decoration: InputDecoration(
                  hintText: 'Dizi veya tür ara...',
                  hintStyle: TextStyle(color: subtitleColor, fontSize: 14),
                  prefixIcon: Icon(Icons.search_rounded, color: subtitleColor),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: subtitleColor,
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
              child: _buildBody(shows, featuredShows, subtitleColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    List<Show> shows,
    List<Show> featuredShows,
    Color subtitleColor,
  ) {
    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded, size: 44, color: subtitleColor),
            const SizedBox(height: 12),
            Text(
              widget.errorMessage!,
              style: TextStyle(fontSize: 14, color: subtitleColor),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: widget.onRefresh,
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
      return Center(
        child: Text(
          'Aramanla eşleşen yapım bulunamadı.',
          style: TextStyle(fontSize: 14, color: subtitleColor),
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
                    isInWatchlist: widget.watchlistIds.contains(show.id),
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
