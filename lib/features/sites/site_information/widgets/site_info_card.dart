import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';
import '../models/site_model.dart';

import 'site_info_row.dart';
import 'site_info_section.dart';
import 'site_progress_bar.dart';
import 'site_milestones_widget.dart';
import 'site_info_utils.dart';

/// Main card displaying site information
class SiteInfoCard extends StatelessWidget {
  final SiteModel site;
  final bool isPendingSelected;

  const SiteInfoCard({
    Key? key,
    required this.site,
    required this.isPendingSelected,
  }) : super(key: key);

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Palette.whiteColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: SiteInfoUtils.getStatusColor(status),
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Palette.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: Palette.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section with Gradient
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: Palette.primaryGradient,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        site.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Palette.whiteColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.category_rounded,
                            size: 14,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            site.type,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(site.status),
              ],
            ),
          ),

          // Content Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: isPendingSelected
                  ? [
                // Pending View - Show all data
                // Location
                SiteInfoRow(
                  icon: Icons.location_on_rounded,
                  iconColor: Palette.primary,
                  label: 'Address',
                  value: site.location,
                ),
                const SizedBox(height: 14),

                // Contractor Info
                SiteInfoSection(
                  icon: Icons.business_rounded,
                  iconColor: Palette.accentOrange,
                  title: 'Contractor',
                  items: [
                    {'label': 'Name', 'value': site.contractor},
                    {'label': 'Supervisor', 'value': site.supervisor},
                    {'label': 'Contact', 'value': site.contactPhone},
                  ],
                ),
                const SizedBox(height: 14),

                // PMC Info
                SiteInfoSection(
                  icon: Icons.business_center_rounded,
                  iconColor: Palette.siteVisitsColor,
                  title: 'PMC',
                  items: [
                    {'label': 'Name', 'value': site.pmcName},
                    {'label': 'Contact', 'value': site.pmcContact},
                  ],
                ),
                const SizedBox(height: 14),

                SiteInfoSection(
                  icon: Icons.schedule_rounded,
                  iconColor: Palette.success,
                  title: 'Schedule',
                  items: [
                    {
                      'label': 'Start Date',
                      'value': SiteInfoUtils.formatDate(site.startDate),
                    },
                    {
                      'label': site.actualEndDate != 'N/A'
                          ? 'Actual End Date'
                          : 'Expected End Date',
                      'value': site.actualEndDate != 'N/A'
                          ? SiteInfoUtils.formatDate(site.actualEndDate)
                          : SiteInfoUtils.formatDate(site.endDate),
                    },
                  ],
                ),
                const SizedBox(height: 18),

                // Progress Section
                SiteProgressBar(progress: site.progress),

                // Milestones
                if (site.milestones.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  SiteMilestonesWidget(milestones: site.milestones),
                ],
              ]
                  : [
                // Completed View - Show limited data
                SiteInfoRow(
                  icon: Icons.business_rounded,
                  iconColor: Palette.accentOrange,
                  label: 'Contractor Name',
                  value: site.contractor,
                ),
                const SizedBox(height: 14),

                // PMC
                SiteInfoRow(
                  icon: Icons.business_center_rounded,
                  iconColor: Palette.siteVisitsColor,
                  label: 'PMC',
                  value: site.pmcName,
                ),
                const SizedBox(height: 14),

                // Start Date
                SiteInfoRow(
                  icon: Icons.calendar_today_rounded,
                  iconColor: Palette.success,
                  label: 'Start Date',
                  value: SiteInfoUtils.formatDate(site.startDate),
                ),
                const SizedBox(height: 14),

                // Completion Date
                SiteInfoRow(
                  icon: Icons.event_available_rounded,
                  iconColor: Palette.primary,
                  label: 'Actual End Date',
                  value: SiteInfoUtils.formatDate(site.actualEndDate),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
