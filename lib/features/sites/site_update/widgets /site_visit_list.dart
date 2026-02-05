import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';

import 'site_visit_card.dart';
import 'empty_site_visits_state.dart';

/// Displays a filtered list of site visits based on project status (Ongoing/Completed)
class SiteVisitList extends StatelessWidget {
  final List<Map<String, dynamic>> recentUpdates;
  final List<Map<String, dynamic>> allProjects;
  final bool isPendingSelected;

  const SiteVisitList({
    Key? key,
    required this.recentUpdates,
    required this.allProjects,
    required this.isPendingSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Filter updates based on selected phase
    final filteredUpdates = recentUpdates.where((update) {
      final project = update['project'] as Map<String, dynamic>?;

      if (project == null) return false;

      final projectId = project['id'];
      final matchingProject = allProjects.firstWhere(
            (p) => p['id'] == projectId,
        orElse: () => {},
      );

      if (matchingProject.isEmpty) return false;

      final phase = matchingProject['phase']?.toString().toUpperCase() ?? 'N/A';

      if (isPendingSelected) {
        return phase == 'ONGOING';
      } else {
        return phase == 'COMPLETED';
      }
    }).toList();

    final sortedUpdates = List<Map<String, dynamic>>.from(filteredUpdates);
    sortedUpdates.sort((a, b) {
      final dateA = a['created_at']?.toString() ?? '';
      final dateB = b['created_at']?.toString() ?? '';
      return dateB.compareTo(dateA); // Descending order (newest first)
    });

    if (recentUpdates.isEmpty) {
      return EmptySiteVisitsState();
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: sortedUpdates.length,
      itemBuilder: (context, index) {
        final update = sortedUpdates[index];
        return SiteVisitCard(update: update);
      },
    );
  }
}
