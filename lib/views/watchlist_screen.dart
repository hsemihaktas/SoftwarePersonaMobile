import 'package:cineshelf/components/empty_watchlist_box.dart';
import 'package:cineshelf/components/watchlist_tile.dart';
import 'package:cineshelf/models/show_model.dart';
import 'package:cineshelf/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class WatchlistScreen extends StatelessWidget {
  final List<Show> allShows;
  final Set<int> watchlistIds;
  final Future<void> Function(int showId) onRemove;
  final Future<void> Function() onClear;
  final Future<void> Function(Show show, String heroTag) onOpenDetail;
  final VoidCallback onExploreTap;

  const WatchlistScreen({
    super.key,
    required this.allShows,
    required this.watchlistIds,
    required this.onRemove,
    required this.onClear,
    required this.onOpenDetail,
    required this.onExploreTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final titleColor = colors.textPrimary;
    final subtitleColor = colors.textSecondary;

    final items =
        allShows.where((show) => watchlistIds.contains(show.id)).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'İzleme Listem',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      items.isEmpty
                          ? 'Henüz eklenen yapım yok.'
                          : 'Toplam ${items.length} yapım kayıtlı.',
                      style: TextStyle(fontSize: 13, color: subtitleColor),
                    ),
                  ],
                ),
                if (items.isNotEmpty)
                  TextButton(
                    onPressed: onClear,
                    child: const Text(
                      'Temizle',
                      style: TextStyle(color: Color(0xFFEF4444)),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? EmptyWatchlistBox(onExploreTap: onExploreTap)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final show = items[index];
                      final heroTag = 'watchlist-show-${show.id}';
                      return WatchlistTile(
                        show: show,
                        heroTag: heroTag,
                        onTap: () => onOpenDetail(show, heroTag),
                        onRemove: () => onRemove(show.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
