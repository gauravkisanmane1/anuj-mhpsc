import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

/// Widget to display milestone badges
class SiteMilestonesWidget extends StatelessWidget {
  final List<String> milestones;

  const SiteMilestonesWidget({
    Key? key,
    required this.milestones,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Current Milestones',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Palette.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: milestones.map<Widget>((milestone) {
            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                gradient: Palette.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                milestone,
                style: const TextStyle(
                  color: Palette.whiteColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
