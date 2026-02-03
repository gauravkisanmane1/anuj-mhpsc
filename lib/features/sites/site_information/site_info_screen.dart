import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';
import 'package:mhpsc/features/sites/site_information/services/site_service.dart';


import 'models/site_model.dart';

class SiteInfoScreen extends StatefulWidget {
  @override
  _SiteInfoScreenState createState() => _SiteInfoScreenState();
}

class _SiteInfoScreenState extends State<SiteInfoScreen> {
  List<SiteModel> siteData = [];
  bool isLoading = false;
  bool isPendingSelected = true; // true for Pending (ONGOING), false for Completed
  final SiteService _siteService = SiteService();

  @override
  void initState() {
    super.initState();
    _fetchAllProjects();
  }

  Future<void> _fetchAllProjects() async {
    setState(() {
      isLoading = true;
    });

    final sites = await _siteService.fetchAllProjects();

    if (mounted) {
      setState(() {
        siteData = sites;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter sites based on selection
    final filteredSites = siteData.where((site) {
      final status = site.status;
      if (isPendingSelected) {
        return status == 'ONGOING';
      } else {
        return status == 'COMPLETED';
      }
    }).toList();

    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: Palette.scaffoldBackground,
        appBar: AppBar(
          title: const Text(
            'Site Information',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          backgroundColor: Palette.primary,
          foregroundColor: Palette.whiteColor,
          elevation: 0,
          flexibleSpace: Container(
            decoration: const BoxDecoration(gradient: Palette.primaryGradient),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Header
              _buildSectionHeader(
                title: 'Assigned Sites',
                icon: Icons.location_city_rounded,
              ),
              const SizedBox(height: 16),

              // Toggle Switch Button
              _buildToggleSwitch(),
              const SizedBox(height: 16),

              // Content
              if (isLoading)
                _buildLoadingState()
              else if (filteredSites.isEmpty)
                _buildEmptyState()
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredSites.length,
                  itemBuilder: (context, index) {
                    final site = filteredSites[index];
                    return _buildSiteCard(context, site);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({required String title, required IconData icon}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Palette.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Palette.primary, size: 22),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Palette.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildToggleSwitch() {
    return Container(
      decoration: BoxDecoration(
        color: Palette.cardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: Palette.cardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  isPendingSelected = true;
                });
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
                      color:
                      isPendingSelected
                          ? Palette.whiteColor
                          : Palette.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  isPendingSelected = false;
                });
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
                      color:
                      !isPendingSelected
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

  Widget _buildLoadingState() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(color: Palette.primary, strokeWidth: 3),
            const SizedBox(height: 16),
            const Text(
              'Loading sites...',
              style: TextStyle(fontSize: 14, color: Palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Palette.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: Palette.cardShadow,
      ),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Palette.textMuted.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_off_rounded,
                size: 40,
                color: Palette.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No sites found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Palette.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'There are no assigned sites available',
              style: TextStyle(fontSize: 13, color: Palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSiteCard(BuildContext context, SiteModel site) {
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
              children:
              isPendingSelected
                  ? [
                // Pending View - Show all data
                // Location
                _buildInfoRow(
                  icon: Icons.location_on_rounded,
                  iconColor: Palette.primary,
                  label: 'Address',
                  value: site.location,
                ),
                const SizedBox(height: 14),

                // Contractor Info
                _buildInfoSection(
                  icon: Icons.business_rounded,
                  iconColor: Palette.accentOrange,
                  title: 'Contractor',
                  items: [
                    {'label': 'Name', 'value': site.contractor},
                    {
                      'label': 'Supervisor',
                      'value': site.supervisor,
                    },
                    {
                      'label': 'Contact',
                      'value': site.contactPhone,
                    },
                  ],
                ),
                const SizedBox(height: 14),

                // PMC Info
                _buildInfoSection(
                  icon: Icons.business_center_rounded,
                  iconColor: Palette.siteVisitsColor,
                  title: 'PMC',
                  items: [
                    {'label': 'Name', 'value': site.pmcName},
                    {'label': 'Contact', 'value': site.pmcContact},
                  ],
                ),
                const SizedBox(height: 14),

                _buildInfoSection(
                  icon: Icons.schedule_rounded,
                  iconColor: Palette.success,
                  title: 'Schedule',
                  items: [
                    {
                      'label': 'Start Date',
                      'value': _formatDate(site.startDate),
                    },
                    {
                      'label':
                      site.actualEndDate != 'N/A'
                          ? 'Actual End Date'
                          : 'Expected End Date',
                      'value':
                      site.actualEndDate != 'N/A'
                          ? _formatDate(site.actualEndDate)
                          : _formatDate(site.endDate),
                    },
                  ],
                ),
                const SizedBox(height: 18),

                // Progress Section
                _buildProgressSection(site.progress),

                // Milestones
                if (site.milestones.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  _buildMilestonesSection(site.milestones),
                ],
              ]
                  : [

                _buildInfoRow(
                  icon: Icons.business_rounded,
                  iconColor: Palette.accentOrange,
                  label: 'Contractor Name',
                  value: site.contractor,
                ),
                const SizedBox(height: 14),

                // PMC
                _buildInfoRow(
                  icon: Icons.business_center_rounded,
                  iconColor: Palette.siteVisitsColor,
                  label: 'PMC',
                  value: site.pmcName,
                ),
                const SizedBox(height: 14),

                // Start Date
                _buildInfoRow(
                  icon: Icons.calendar_today_rounded,
                  iconColor: Palette.success,
                  label: 'Start Date',
                  value: _formatDate(site.startDate),
                ),
                const SizedBox(height: 14),

                // Completion Date
                _buildInfoRow(
                  icon: Icons.event_available_rounded,
                  iconColor: Palette.primary,
                  label: 'Actual End Date',
                  value: _formatDate(site.actualEndDate),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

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
          color: _getStatusColor(status),
          fontWeight: FontWeight.w600,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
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
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Palette.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: Palette.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoSection({
    required IconData icon,
    required Color iconColor,
    required String title,
    required List<Map<String, String>> items,
  }) {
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

  Widget _buildProgressSection(double progress) {
    int percentage = (progress * 100).toInt();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Overall Progress',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Palette.textPrimary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _getProgressColor(percentage).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$percentage%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _getProgressColor(percentage),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Palette.border,
            valueColor: AlwaysStoppedAnimation<Color>(
              _getProgressColor(percentage),
            ),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildMilestonesSection(List<String> milestones) {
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
          children:
          milestones.map<Widget>((milestone) {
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Palette.success;
      case 'in progress':
      case 'ongoing': // Handle both casing
        return Palette.primary;
      case 'planning':
        return Palette.warning;
      case 'proposed':
        return Palette.info;
      default:
        return Palette.textSecondary;
    }
  }

  Color _getProgressColor(int percentage) {
    if (percentage >= 75) {
      return Palette.success;
    } else if (percentage >= 50) {
      return Palette.primary;
    } else if (percentage >= 25) {
      return Palette.warning;
    } else {
      return Palette.error;
    }
  }

  /// Formats date string to dd-mm-yyyy format
  String _formatDate(String? dateString) {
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
