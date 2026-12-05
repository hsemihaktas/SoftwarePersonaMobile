import 'package:cineshelf/components/app_toast.dart';
import 'package:cineshelf/components/rating_dialog.dart';
import 'package:cineshelf/components/show_actions_sheet.dart';
import 'package:cineshelf/models/show_model.dart';
import 'package:cineshelf/models/watchlist_entry.dart';
import 'package:cineshelf/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class ShowDetailArgs {
  final Show show;
  final String heroTag;
  final WatchlistEntry? initialEntry;
  final Future<void> Function(WatchStatus status, {int? userRating}) onSetStatus;
  final Future<void> Function(int rating) onUpdateRating;
  final Future<void> Function() onRemove;

  const ShowDetailArgs({
    required this.show,
    required this.heroTag,
    required this.initialEntry,
    required this.onSetStatus,
    required this.onUpdateRating,
    required this.onRemove,
  });
}

class ShowDetailScreen extends StatefulWidget {
  static const String routeName = '/detail';

  final ShowDetailArgs args;

  const ShowDetailScreen({super.key, required this.args});

  @override
  State<ShowDetailScreen> createState() => _ShowDetailScreenState();
}

class _ShowDetailScreenState extends State<ShowDetailScreen> {
  WatchlistEntry? _entry;

  @override
  void initState() {
    super.initState();
    _entry = widget.args.initialEntry;
  }

  Future<void> _selectStatus(WatchStatus status) async {
    if (status == WatchStatus.watched) {
      final rating = await showRatingDialog(
        context,
        showName: widget.args.show.name,
        initialRating: _entry?.userRating,
      );
      if (rating == null) return;
      await widget.args.onSetStatus(status, userRating: rating);
      setState(() {
        _entry = WatchlistEntry(
          showId: widget.args.show.id,
          status: WatchStatus.watched,
          userRating: rating,
        );
      });
      _showFeedback('İzlendi olarak kaydedildi · ★ $rating/5', isSuccess: true);
      return;
    }

    await widget.args.onSetStatus(status);
    setState(() {
      _entry = WatchlistEntry(
        showId: widget.args.show.id,
        status: status,
        userRating: _entry?.userRating,
      );
    });
    _showFeedback('"${status.label}" listesine eklendi', isSuccess: true);
  }

  Future<void> _editRating() async {
    final newRating = await showRatingDialog(
      context,
      showName: widget.args.show.name,
      initialRating: _entry?.userRating,
    );
    if (newRating == null) return;
    await widget.args.onUpdateRating(newRating);
    setState(() {
      _entry = (_entry ?? WatchlistEntry(showId: widget.args.show.id)).copyWith(
        status: WatchStatus.watched,
        userRating: newRating,
      );
    });
    _showFeedback('Puanın güncellendi · ★ $newRating/5', isSuccess: true);
  }

  Future<void> _handleRemove() async {
    await widget.args.onRemove();
    setState(() => _entry = null);
    _showFeedback('İzleme listenden çıkarıldı', isSuccess: false);
  }

  void _showFeedback(String message, {required bool isSuccess}) {
    if (!mounted) return;
    showAppToast(
      context,
      message,
      icon: isSuccess
          ? Icons.check_circle_rounded
          : Icons.remove_circle_outline_rounded,
      iconColor: isSuccess ? const Color(0xFFFBBF24) : const Color(0xFFEF4444),
    );
  }

  @override
  Widget build(BuildContext context) {
    final show = widget.args.show;
    final colors = AppColors.of(context);
    final isWatched = _entry?.status == WatchStatus.watched;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Detay',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (_entry != null)
            IconButton(
              onPressed: () => showShowActionsSheet(
                context,
                show: show,
                entry: _entry!,
                onSelectStatus: _selectStatus,
                onEditRating: _editRating,
                onRemove: _handleRemove,
              ),
              tooltip: 'Seçenekler',
              icon: Icon(
                Icons.more_horiz_rounded,
                color: colors.textPrimary,
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: widget.args.heroTag,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  show.posterOriginal,
                  height: 350,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return SizedBox(
                      height: 350,
                      child: ColoredBox(
                        color: colors.surfaceVariant,
                        child: const Center(
                          child: Icon(
                            Icons.movie_outlined,
                            size: 56,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              show.name,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ...show.genres.map(
                  (genre) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      genre,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: show.status == 'Running'
                        ? (colors.isDark
                            ? const Color(0xFF22C55E).withValues(alpha: 0.18)
                            : const Color(0xFFDCFCE7))
                        : colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    show.status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: show.status == 'Running'
                          ? (colors.isDark
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFF166534))
                          : colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _SpecBox(
                  label: 'PUAN',
                  value: '★ ${show.rating.toStringAsFixed(1)}',
                  colors: colors,
                ),
                const SizedBox(width: 10),
                _SpecBox(label: 'YIL', value: show.year, colors: colors),
                const SizedBox(width: 10),
                _SpecBox(
                  label: 'SÜRE',
                  value: show.runtime > 0 ? '${show.runtime} dk' : '—',
                  colors: colors,
                ),
              ],
            ),
            if (isWatched && _entry?.userRating != null) ...[
              const SizedBox(height: 14),
              Material(
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: colors.accent.withValues(alpha: 0.5)),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _editRating,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SENİN PUANIN',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: colors.textSecondary,
                                letterSpacing: 0.7,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                ...List.generate(5, (i) {
                                  final filled = i < (_entry!.userRating ?? 0);
                                  return Icon(
                                    filled
                                        ? Icons.star_rounded
                                        : Icons.star_border_rounded,
                                    size: 18,
                                    color: colors.accent,
                                  );
                                }),
                                const SizedBox(width: 6),
                                Text(
                                  '${_entry!.userRating} / 5',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: colors.accent,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Düzenle',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: colors.isDark
                                    ? colors.accent
                                    : colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              'Özet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              show.summary,
              style: TextStyle(
                fontSize: 14,
                height: 1.55,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.border, width: 0.8)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              children: WatchStatus.values.map((status) {
                final isSelected = _entry?.status == status;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () => _selectStatus(status),
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          backgroundColor: isSelected
                              ? (status == WatchStatus.watched
                                  ? colors.accent
                                  : colors.primaryButtonBg)
                              : colors.surfaceVariant,
                          foregroundColor: isSelected
                              ? (status == WatchStatus.watched
                                  ? const Color(0xFF121212)
                                  : colors.primaryButtonFg)
                              : colors.textPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(status.icon, size: 16),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                status.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpecBox extends StatelessWidget {
  final String label;
  final String value;
  final AppColors colors;

  const _SpecBox({
    required this.label,
    required this.value,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
