import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

/// Submit button for site visit form with loading states
class SiteVisitSubmitButton extends StatelessWidget {
  final bool isLoading;
  final bool isPendingSelected;
  final String? userId;
  final Function() onPressed;

  const SiteVisitSubmitButton({
    Key? key,
    required this.isLoading,
    required this.isPendingSelected,
    required this.userId,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isLoading
              ? [Palette.textMuted, Palette.textMuted]
              : [Palette.primary, Palette.primaryLight],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isLoading
            ? []
            : [
          BoxShadow(
            color: Palette.primary.withOpacity(0.4),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading || userId == null ? null : onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading)
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Palette.textLight,
                    ),
                  )
                else
                  Icon(
                    Icons.add_location_alt_rounded,
                    color: Palette.textLight,
                    size: 24,
                  ),
                SizedBox(width: 12),
                Text(
                  isLoading
                      ? 'Submitting...'
                      : (isPendingSelected ? 'Add Site Visit' : 'Upload Photo'),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Palette.textLight,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
