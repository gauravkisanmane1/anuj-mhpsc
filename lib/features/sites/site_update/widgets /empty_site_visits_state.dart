import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

/// Empty state widget displayed when no site visits exist
class EmptySiteVisitsState extends StatelessWidget {
  const EmptySiteVisitsState({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: Palette.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Palette.border),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Palette.scaffoldBackground,
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              Icons.location_off_outlined,
              size: 40,
              color: Palette.textMuted,
            ),
          ),
          SizedBox(height: 16),
          Text(
            'No site visits yet',
            style: TextStyle(
              color: Palette.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Your recorded visits will appear here',
            style: TextStyle(color: Palette.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
