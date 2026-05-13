import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

/// A label widget for form sections with an icon and optional required indicator
class FormSectionLabel extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isRequired;

  const FormSectionLabel({
    Key? key,
    required this.label,
    required this.icon,
    this.isRequired = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Palette.primary),
          SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Palette.textPrimary,
            ),
          ),
          if (isRequired)
            Text(
              ' *',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Palette.error,
              ),
            ),
        ],
      ),
    );
  }
}
