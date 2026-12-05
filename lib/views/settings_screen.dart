import 'package:cineshelf/components/app_toast.dart';
import 'package:cineshelf/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  final ValueChanged<bool> onToggleDarkMode;
  final int watchlistCount;
  final Future<void> Function() onClearWatchlist;

  const SettingsScreen({
    super.key,
    required this.onToggleDarkMode,
    required this.watchlistCount,
    required this.onClearWatchlist,
  });

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Listeyi temizle?'),
        content: Text(
          'İzleme listendeki $watchlistCount yapım kalıcı olarak kaldırılacak.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFEF4444),
            ),
            child: const Text('Temizle'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await onClearWatchlist();
      if (!context.mounted) return;
      showAppToast(
        context,
        'İzleme listesi temizlendi',
        icon: Icons.delete_outline_rounded,
        iconColor: const Color(0xFFEF4444),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = colors.isDark;
    final cardColor = colors.surface;
    final borderColor = colors.border;
    final titleColor = colors.textPrimary;
    final subtitleColor = colors.textSecondary;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Text(
            'Ayarlar',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: titleColor,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Görünüm ve izleme listesi tercihlerin.',
            style: TextStyle(fontSize: 13, color: subtitleColor),
          ),
          const SizedBox(height: 20),
          _SectionLabel(label: 'GÖRÜNÜM', color: subtitleColor),
          const SizedBox(height: 8),
          _SettingsCard(
            color: cardColor,
            borderColor: borderColor,
            child: SwitchListTile(
              value: isDark,
              onChanged: onToggleDarkMode,
              secondary: Icon(
                isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: isDark ? colors.accent : titleColor,
              ),
              title: Text(
                'Karanlık Mod',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: titleColor,
                ),
              ),
              subtitle: Text(
                isDark ? 'Koyu sinematik tema aktif' : 'Açık tema aktif',
                style: TextStyle(fontSize: 12.5, color: subtitleColor),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(label: 'VERİ & LİSTE', color: subtitleColor),
          const SizedBox(height: 8),
          _SettingsCard(
            color: cardColor,
            borderColor: borderColor,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.bookmarks_outlined, color: titleColor),
                  title: Text(
                    'İzleme Listesi',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  trailing: Text(
                    '$watchlistCount yapım',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: subtitleColor,
                    ),
                  ),
                ),
                Divider(height: 1, color: borderColor),
                ListTile(
                  enabled: watchlistCount > 0,
                  onTap:
                      watchlistCount > 0 ? () => _confirmClear(context) : null,
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: watchlistCount > 0 ? colors.danger : subtitleColor,
                  ),
                  title: Text(
                    'İzleme Listesini Temizle',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: watchlistCount > 0 ? colors.danger : subtitleColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(label: 'HAKKINDA', color: subtitleColor),
          const SizedBox(height: 8),
          _SettingsCard(
            color: cardColor,
            borderColor: borderColor,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.movie_filter_outlined, color: titleColor),
                  title: Text(
                    'CineShelf',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  subtitle: Text(
                    'Mini Dizi & Film Kataloğu · v1.0',
                    style: TextStyle(fontSize: 12.5, color: subtitleColor),
                  ),
                ),
                Divider(height: 1, color: borderColor),
                ListTile(
                  leading: Icon(Icons.cloud_outlined, color: titleColor),
                  title: Text(
                    'Veri Kaynağı',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  trailing: Text(
                    'TVMaze API',
                    style: TextStyle(fontSize: 13, color: subtitleColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Color color;
  final Color borderColor;
  final Widget child;

  const _SettingsCard({
    required this.color,
    required this.borderColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final Color color;

  const _SectionLabel({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
