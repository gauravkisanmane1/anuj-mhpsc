import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

/// Grouped information section (e.g., Contractor, PMC, Schedule)
class SiteInfoSection extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final List<Map<String, String>> items;

  const SiteInfoSection({
    Key? key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.items,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  color: Palette.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              ...items.map(
                    (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    '${item['label']}: ${item['value']}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Palette.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
