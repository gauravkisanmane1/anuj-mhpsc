import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

/// Empty state widget shown when no sites are found
class EmptySitesState extends StatelessWidget {
  const EmptySitesState({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Palette.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: Palette.cardShadow,
      ),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Palette.textMuted.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_off_rounded,
                size: 40,
                color: Palette.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No sites found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Palette.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'There are no assigned sites available',
              style: TextStyle(fontSize: 13, color: Palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
