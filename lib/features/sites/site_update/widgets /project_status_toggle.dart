import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

/// Toggle switch to filter between Ongoing and Completed project statuses
class ProjectStatusToggle extends StatelessWidget {
  final bool isPendingSelected;
  final Function(bool) onToggle;
  final Function() onResetSelection;

  const ProjectStatusToggle({
    Key? key,
    required this.isPendingSelected,
    required this.onToggle,
    required this.onResetSelection,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Palette.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: Palette.cardShadow,
        border: Border.all(color: Palette.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (!isPendingSelected) {
                  onToggle(true);
                  onResetSelection();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  gradient: isPendingSelected ? Palette.primaryGradient : null,
                  color: isPendingSelected ? null : Colors.transparent,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                ),
                child: Center(
                  child: Text(
                    'Ongoing',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isPendingSelected
                          ? Palette.whiteColor
                          : Palette.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Container(width: 1, height: 40, color: Palette.border),
          Expanded(
            child: GestureDetector(
              onTap: () {
                if (isPendingSelected) {
                  onToggle(false);
                  onResetSelection();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  gradient: !isPendingSelected ? Palette.primaryGradient : null,
                  color: !isPendingSelected ? null : Colors.transparent,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(12),
                    bottomRight: Radius.circular(12),
                  ),
                ),
                child: Center(
                  child: Text(
                    'Completed',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: !isPendingSelected
                          ? Palette.whiteColor
                          : Palette.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
