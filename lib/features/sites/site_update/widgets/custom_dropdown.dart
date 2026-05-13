import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

/// Custom styled dropdown with loading state support
class CustomDropdown extends StatelessWidget {
  final String? value;
  final List<DropdownMenuItem<String?>> items;
  final Function(String?) onChanged;
  final bool isLoading;
  final String loadingText;

  const CustomDropdown({
    Key? key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.isLoading = false,
    this.loadingText = 'Loading...',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Palette.scaffoldBackground,
        border: Border.all(color: Palette.border, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: isLoading
          ? Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Palette.primary,
              ),
            ),
            SizedBox(width: 12),
            Text(
              loadingText,
              style: TextStyle(fontSize: 15, color: Palette.textMuted),
            ),
          ],
        ),
      )
          : DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: value,
          isExpanded: true,
          icon: Container(
            padding: EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Palette.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Palette.primary,
              size: 20,
            ),
          ),
          onChanged: (val) => onChanged(val),
          items: items,
        ),
      ),
    );
  }
}
