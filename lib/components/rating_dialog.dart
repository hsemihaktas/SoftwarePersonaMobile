import 'package:cineshelf/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

Future<int?> showRatingDialog(
  BuildContext context, {
  required String showName,
  int? initialRating,
}) {
  return showDialog<int>(
    context: context,
    builder: (context) => _RatingDialog(
      showName: showName,
      initialRating: initialRating ?? 0,
    ),
  );
}

class _RatingDialog extends StatefulWidget {
  final String showName;
  final int initialRating;

  const _RatingDialog({
    required this.showName,
    required this.initialRating,
  });

  @override
  State<_RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<_RatingDialog> {
  late int _selectedRating;

  @override
  void initState() {
    super.initState();
    _selectedRating = widget.initialRating.clamp(0, 5);
  }

  String get _ratingLabel => switch (_selectedRating) {
        0 => 'Puanlamak için bir yıldız seç',
        1 => '1 / 5 · Beğenmedim',
        2 => '2 / 5 · İdare eder',
        3 => '3 / 5 · Güzel',
        4 => '4 / 5 · Çok iyi',
        _ => '5 / 5 · Başyapıt',
      };

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final canSave = _selectedRating > 0;

    return AlertDialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        widget.showName,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: colors.textPrimary,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Bu yapıma 5 üzerinden kaç puan verirsin?',
            style: TextStyle(fontSize: 13.5, color: colors.textSecondary),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starValue = index + 1;
              final isSelected = starValue <= _selectedRating;
              return IconButton(
                onPressed: () => setState(() => _selectedRating = starValue),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                constraints: const BoxConstraints(),
                icon: Icon(
                  isSelected ? Icons.star_rounded : Icons.star_border_rounded,
                  size: 38,
                  color: isSelected ? colors.accent : colors.textSecondary,
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Text(
            _ratingLabel,
            style: TextStyle(
              fontSize: 13,
              fontWeight: canSave ? FontWeight.w600 : FontWeight.w400,
              color: canSave ? colors.textPrimary : colors.textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Vazgeç', style: TextStyle(color: colors.textSecondary)),
        ),
        ElevatedButton(
          onPressed: canSave
              ? () => Navigator.pop(context, _selectedRating)
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.primaryButtonBg,
            foregroundColor: colors.primaryButtonFg,
            disabledBackgroundColor: colors.surfaceVariant,
            disabledForegroundColor: colors.textSecondary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Kaydet',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
