import 'package:cineshelf/models/show_model.dart';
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

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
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
                    return const SizedBox(
                      height: 360,
                      child: ColoredBox(
                        color: Color(0xFFF3F4F6),
                        child: Center(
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
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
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
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      genre,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF374151),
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
                        : const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    show.status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: show.status == 'Running'
                          ? const Color(0xFF166534)
                          : const Color(0xFF374151),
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
                ),
                const SizedBox(width: 10),
                _SpecBox(label: 'YIL', value: show.year),
                const SizedBox(width: 10),
                _SpecBox(
                  label: 'SÜRE',
                  value: show.runtime > 0 ? '${show.runtime} dk' : '—',
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Özet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              show.summary,
              style: const TextStyle(
                fontSize: 14,
                height: 1.55,
                color: Color(0xFF4B5563),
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
                    : const Color(0xFF111827),
                foregroundColor: Colors.white,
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

  const _SpecBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF9CA3AF),
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
