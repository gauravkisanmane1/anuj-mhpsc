import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

/// Progress bar widget with percentage display
class SiteProgressBar extends StatelessWidget {
  final double progress;

  const SiteProgressBar({
    Key? key,
    required this.progress,
  }) : super(key: key);

  /// Maps progress percentage to color
  Color _getProgressColor(int percentage) {
    if (percentage >= 75) {
      return Palette.success;
    } else if (percentage >= 50) {
      return Palette.primary;
    } else if (percentage >= 25) {
      return Palette.warning;
    } else {
      return Palette.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    int percentage = (progress * 100).toInt();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Overall Progress',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Palette.textPrimary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _getProgressColor(percentage).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$percentage%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _getProgressColor(percentage),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Palette.border,
            valueColor: AlwaysStoppedAnimation<Color>(
              _getProgressColor(percentage),
            ),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
