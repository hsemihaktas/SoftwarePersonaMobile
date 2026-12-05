import 'package:cineshelf/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class EmptyWatchlistBox extends StatelessWidget {
  final VoidCallback onExploreTap;

  const EmptyWatchlistBox({super.key, required this.onExploreTap});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = colors.isDark;
    final titleColor = colors.textPrimary;
    final subtitleColor = colors.textSecondary;
    final circleColor = colors.surfaceVariant;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bookmark_border_rounded,
                size: 48,
                color: Color(0xFF9CA3AF),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'İzleme listen henüz boş',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: titleColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Beğendiğin yapımları keşfet ve izleme listene ekleyerek takip et.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: subtitleColor,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: onExploreTap,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isDark ? const Color(0xFFFBBF24) : const Color(0xFF111827),
                foregroundColor:
                    isDark ? const Color(0xFF111827) : Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Keşfet\'e Dön',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
