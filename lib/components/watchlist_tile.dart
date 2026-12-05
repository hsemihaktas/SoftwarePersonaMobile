import 'package:cineshelf/components/show_actions_sheet.dart';
import 'package:cineshelf/models/show_model.dart';
import 'package:cineshelf/models/watchlist_entry.dart';
import 'package:cineshelf/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class WatchlistTile extends StatelessWidget {
  final Show show;
  final WatchlistEntry entry;
  final String heroTag;
  final VoidCallback onTap;
  final ValueChanged<WatchStatus> onChangeStatus;
  final VoidCallback onEditRating;
  final VoidCallback onRemove;

  const WatchlistTile({
    super.key,
    required this.show,
    required this.entry,
    required this.heroTag,
    required this.onTap,
    required this.onChangeStatus,
    required this.onEditRating,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isWatched = entry.status == WatchStatus.watched;

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Hero(
                tag: heroTag,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    show.posterMedium,
                    width: 60,
                    height: 86,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return SizedBox(
                        width: 60,
                        height: 86,
                        child: ColoredBox(
                          color: colors.surfaceVariant,
                          child: const Icon(
                            Icons.movie_outlined,
                            color: Colors.grey,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      show.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${show.genres.take(2).join(' · ')} · ${show.year}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: colors.accent,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          show.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colors.textSecondary,
                          ),
                        ),
                        if (isWatched) ...[
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: onEditRating,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: colors.accent.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: colors.accent.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: 13,
                                    color: colors.accent,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    entry.userRating != null
                                        ? 'Puanın: ${entry.userRating}/5'
                                        : 'Puanla',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: colors.isDark
                                          ? colors.accent
                                          : colors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 11.5,
                                    color: colors.isDark
                                        ? colors.accent
                                        : colors.textPrimary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => showShowActionsSheet(
                  context,
                  show: show,
                  entry: entry,
                  onSelectStatus: onChangeStatus,
                  onEditRating: onEditRating,
                  onRemove: onRemove,
                ),
                tooltip: 'Seçenekler',
                icon: Icon(
                  Icons.more_horiz_rounded,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
