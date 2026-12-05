import 'package:cineshelf/components/app_toast.dart';
import 'package:cineshelf/components/empty_watchlist_box.dart';
import 'package:cineshelf/components/rating_dialog.dart';
import 'package:cineshelf/components/watchlist_tile.dart';
import 'package:cineshelf/models/show_model.dart';
import 'package:cineshelf/models/watchlist_entry.dart';
import 'package:cineshelf/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class WatchlistScreen extends StatefulWidget {
  final List<Show> allShows;
  final Map<int, WatchlistEntry> entries;
  final Future<void> Function(int showId, WatchStatus status, {int? userRating})
      onSetStatus;
  final Future<void> Function(int showId, int rating) onUpdateRating;
  final Future<void> Function(int showId) onRemove;
  final Future<void> Function() onClear;
  final Future<void> Function(Show show, String heroTag) onOpenDetail;
  final VoidCallback onExploreTap;

  const WatchlistScreen({
    super.key,
    required this.allShows,
    required this.entries,
    required this.onSetStatus,
    required this.onUpdateRating,
    required this.onRemove,
    required this.onClear,
    required this.onOpenDetail,
    required this.onExploreTap,
  });

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  WatchStatus _selectedTab = WatchStatus.planToWatch;

  int _countFor(WatchStatus status) {
    return widget.entries.values.where((e) => e.status == status).length;
  }

  List<Show> _showsFor(WatchStatus status) {
    return widget.allShows
        .where((show) => widget.entries[show.id]?.status == status)
        .toList();
  }

  Future<void> _handleChangeStatus(Show show, WatchStatus newStatus) async {
    if (newStatus == WatchStatus.watched) {
      final rating = await showRatingDialog(
        context,
        showName: show.name,
        initialRating: widget.entries[show.id]?.userRating,
      );
      if (rating == null) return;
      await widget.onSetStatus(show.id, newStatus, userRating: rating);
      if (!mounted) return;
      showAppToast(context, '${show.name} · İzlendi (★ $rating/5)');
      return;
    }

    await widget.onSetStatus(show.id, newStatus);
  }

  Future<void> _handleEditRating(Show show) async {
    final newRating = await showRatingDialog(
      context,
      showName: show.name,
      initialRating: widget.entries[show.id]?.userRating,
    );
    if (newRating == null) return;
    await widget.onUpdateRating(show.id, newRating);
    if (!mounted) return;
    showAppToast(context, '${show.name} puanı güncellendi · ★ $newRating/5');
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final totalCount = widget.entries.length;
    final visibleShows = _showsFor(_selectedTab);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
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
                        color: colors.textPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      totalCount == 0
                          ? 'Henüz eklenen yapım yok.'
                          : 'Toplam $totalCount yapım kayıtlı.',
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (totalCount > 0)
                  TextButton(
                    onPressed: widget.onClear,
                    child: Text(
                      'Temizle',
                      style: TextStyle(color: colors.danger),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: WatchStatus.values.map((status) {
                  final isActive = _selectedTab == status;
                  final count = _countFor(status);
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = status),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: isActive ? colors.surface : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: colors.isDark ? 0.3 : 0.06,
                                    ),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          '${status.label} ($count)',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isActive ? FontWeight.w700 : FontWeight.w500,
                            color: isActive
                                ? colors.textPrimary
                                : colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: totalCount == 0
                ? EmptyWatchlistBox(onExploreTap: widget.onExploreTap)
                : visibleShows.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _selectedTab.icon,
                                size: 42,
                                color: colors.textSecondary,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '"${_selectedTab.label}" listesinde henüz yapım yok.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        itemCount: visibleShows.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final show = visibleShows[index];
                          final entry = widget.entries[show.id]!;
                          final heroTag = 'watchlist-show-${show.id}';
                          return WatchlistTile(
                            show: show,
                            entry: entry,
                            heroTag: heroTag,
                            onTap: () => widget.onOpenDetail(show, heroTag),
                            onChangeStatus: (newStatus) =>
                                _handleChangeStatus(show, newStatus),
                            onEditRating: () => _handleEditRating(show),
                            onRemove: () => widget.onRemove(show.id),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
