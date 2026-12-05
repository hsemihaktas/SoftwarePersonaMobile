import 'package:cineshelf/models/show_model.dart';
import 'package:cineshelf/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class ShowDetailArgs {
  final Show show;
  final String heroTag;
  final bool isInWatchlist;
  final Future<void> Function() onToggleWatchlist;

  const ShowDetailArgs({
    required this.show,
    required this.heroTag,
    required this.isInWatchlist,
    required this.onToggleWatchlist,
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
  late bool _isInWatchlist;

  @override
  void initState() {
    super.initState();
    _isInWatchlist = widget.args.isInWatchlist;
  }

  Future<void> _handleToggle() async {
    await widget.args.onToggleWatchlist();
    setState(() => _isInWatchlist = !_isInWatchlist);

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _isInWatchlist
                ? 'İzleme listene eklendi'
                : 'İzleme listenden çıkarıldı',
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: _isInWatchlist
              ? const Color(0xFF16A34A)
              : const Color(0xFF374151),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final show = widget.args.show;
    final colors = AppColors.of(context);
    final isDark = colors.isDark;
    final bgColor = colors.background;
    final titleColor = colors.textPrimary;
    final bodyColor = colors.textSecondary;
    final chipBg = colors.surfaceVariant;
    final chipText = colors.textPrimary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: bgColor,
        title: const Text(
          'Detay',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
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
                  height: 360,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return SizedBox(
                      height: 360,
                      child: ColoredBox(
                        color: chipBg,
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
                color: titleColor,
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
                      color: chipBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      genre,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: chipText,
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
                        ? const Color(0xFFDCFCE7)
                        : chipBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    show.status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: show.status == 'Running'
                          ? const Color(0xFF166534)
                          : chipText,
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
                  isDark: isDark,
                ),
                const SizedBox(width: 10),
                _SpecBox(label: 'YIL', value: show.year, isDark: isDark),
                const SizedBox(width: 10),
                _SpecBox(
                  label: 'SÜRE',
                  value: show.runtime > 0 ? '${show.runtime} dk' : '—',
                  isDark: isDark,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Özet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              show.summary,
              style: TextStyle(
                fontSize: 14,
                height: 1.55,
                color: bodyColor,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _handleToggle,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isInWatchlist
                    ? const Color(0xFF374151)
                    : (isDark
                        ? const Color(0xFFFBBF24)
                        : const Color(0xFF111827)),
                foregroundColor: (!_isInWatchlist && isDark)
                    ? const Color(0xFF111827)
                    : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: Icon(
                _isInWatchlist
                    ? Icons.bookmark_remove_outlined
                    : Icons.bookmark_add_outlined,
              ),
              label: Text(
                _isInWatchlist
                    ? 'İzleme Listesinden Çıkar'
                    : 'İzleme Listesine Ekle',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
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
  final bool isDark;

  const _SpecBox({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? const Color(0xFF2F2F2F) : const Color(0xFFE5E7EB),
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF9CA3AF),
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF111827),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
