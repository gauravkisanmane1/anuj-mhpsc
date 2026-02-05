import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

/// Utility methods for site information
class SiteInfoUtils {
  /// Maps status string to color
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Palette.success;
      case 'in progress':
      case 'ongoing':
        return Palette.primary;
      case 'planning':
        return Palette.warning;
      case 'proposed':
        return Palette.info;
      default:
        return Palette.textSecondary;
    }
  }

  /// Formats date string to dd-mm-yyyy format
  static String formatDate(String? dateString) {
    if (dateString == null || dateString == 'N/A' || dateString.isEmpty) {
      return 'N/A';
    }

    try {
      // Handle ISO date format (e.g., "2024-02-28" or "2024-02-28T10:30:00Z")
      String datePart = dateString;
      if (dateString.contains('T')) {
        datePart = dateString.split('T')[0];
      }

      // Parse the date
      List<String> parts = datePart.split('-');
      if (parts.length == 3) {
        String year = parts[0];
        String month = parts[1].padLeft(2, '0');
        String day = parts[2].padLeft(2, '0');
        return '$day-$month-$year';
      }
      return datePart;
    } catch (e) {
      return dateString;
    }
  }
}
