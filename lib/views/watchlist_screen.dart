import 'package:cineshelf/components/empty_watchlist_box.dart';
import 'package:cineshelf/components/watchlist_tile.dart';
import 'package:cineshelf/models/show_model.dart';
import 'package:material_ui/material_ui.dart';

class WatchlistArgs {
  final List<Show> allShows;
  final Set<int> watchlistIds;
  final Future<void> Function(int showId) onRemove;
  final Future<void> Function() onClear;
  final Future<void> Function(Show show, String heroTag) onOpenDetail;

  const WatchlistArgs({
    required this.allShows,
    required this.watchlistIds,
    required this.onRemove,
    required this.onClear,
    required this.onOpenDetail,
  });
}

class WatchlistScreen extends StatefulWidget {
  static const String routeName = '/watchlist';

  final WatchlistArgs args;

  const WatchlistScreen({super.key, required this.args});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  List<Show> get _items => widget.args.allShows
      .where((show) => widget.args.watchlistIds.contains(show.id))
      .toList();

  Future<void> _handleRemove(int id) async {
    await widget.args.onRemove(id);
    if (mounted) setState(() {});
  }

  Future<void> _handleClear() async {
    await widget.args.onClear();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'İzleme Listem',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: _handleClear,
              child: const Text(
                'Temizle',
                style: TextStyle(color: Color(0xFFEF4444)),
              ),
            ),
        ],
      ),
      body: items.isEmpty
          ? EmptyWatchlistBox(onExploreTap: () => Navigator.pop(context))
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final show = items[index];
                      final heroTag = 'watchlist-show-${show.id}';
                      return WatchlistTile(
                        show: show,
                        heroTag: heroTag,
                        onTap: () async {
                          await widget.args.onOpenDetail(show, heroTag);
                          if (mounted) setState(() {});
                        },
                        onRemove: () => _handleRemove(show.id),
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Toplam ${items.length} yapım',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF111827),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text('Keşfetmeye Devam Et'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
