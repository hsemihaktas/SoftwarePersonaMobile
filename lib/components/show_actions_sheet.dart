import 'package:cineshelf/models/show_model.dart';
import 'package:cineshelf/models/watchlist_entry.dart';
import 'package:cineshelf/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showShowActionsSheet(
  BuildContext context, {
  required Show show,
  required WatchlistEntry entry,
  required ValueChanged<WatchStatus> onSelectStatus,
  required VoidCallback onEditRating,
  required VoidCallback onRemove,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) {
      final colors = AppColors.of(sheetContext);
      final isWatched = entry.status == WatchStatus.watched;

      return Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      show.posterMedium,
                      width: 46,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => SizedBox(
                        width: 46,
                        height: 64,
                        child: ColoredBox(
                          color: colors.surfaceVariant,
                          child: Icon(
                            Icons.movie_outlined,
                            color: colors.textSecondary,
                          ),
                        ),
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
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${show.primaryGenre} · ${show.year} · ★ ${show.rating.toStringAsFixed(1)}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'DURUM DEĞİŞTİR',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: WatchStatus.values.map((status) {
                  final isSelected = entry.status == status;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Material(
                        color: isSelected
                            ? (status == WatchStatus.watched
                                ? colors.accent
                                : colors.primaryButtonBg)
                            : colors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.pop(sheetContext);
                            onSelectStatus(status);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 6,
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  status.icon,
                                  size: 20,
                                  color: isSelected
                                      ? (status == WatchStatus.watched
                                          ? const Color(0xFF121212)
                                          : colors.primaryButtonFg)
                                      : colors.textPrimary,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  status.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? (status == WatchStatus.watched
                                            ? const Color(0xFF121212)
                                            : colors.primaryButtonFg)
                                        : colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (isWatched) ...[
                const SizedBox(height: 12),
                Material(
                  color: colors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    onTap: () {
                      Navigator.pop(sheetContext);
                      onEditRating();
                    },
                    leading: Icon(Icons.star_rounded, color: colors.accent),
                    title: Text(
                      entry.userRating != null
                          ? 'Puanı Düzenle (${entry.userRating}/5)'
                          : 'Puan Ver',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colors.textPrimary,
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Material(
                color: colors.danger.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () {
                    Navigator.pop(sheetContext);
                    onRemove();
                  },
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: colors.danger,
                  ),
                  title: Text(
                    'İzleme Listesinden Çıkar',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.danger,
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
}
