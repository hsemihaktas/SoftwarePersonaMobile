import 'package:cineshelf/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

void showAppToast(
  BuildContext context,
  String message, {
  IconData icon = Icons.check_circle_rounded,
  Color? iconColor,
}) {
  final colors = AppColors.of(context);
  final bgColor = colors.isDark ? const Color(0xFF262626) : Colors.white;
  final borderColor =
      colors.isDark ? const Color(0xFF3A3A3A) : const Color(0xFFE5E7EB);
  final defaultIconColor =
      colors.isDark ? colors.accent : const Color(0xFF16A34A);

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: colors.isDark ? 6 : 4,
        backgroundColor: bgColor,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: borderColor),
        ),
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: iconColor ?? defaultIconColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: colors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}
