import 'package:flutter/material.dart';
import 'package:mhpsc/core/theme/app_palette.dart';
import 'package:mhpsc/features/sites/site_information/services/site_service.dart';

import 'models/site_model.dart';
import 'widgets/section_header_widget.dart';
import 'widgets/site_status_toggle.dart';
import 'widgets/loading_state_widget.dart';
import 'widgets/empty_sites_state.dart';
import 'widgets/site_info_card.dart';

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
              SectionHeaderWidget(
                title: 'Assigned Sites',
                icon: Icons.location_city_rounded,
              ),
              const SizedBox(height: 16),

              // Toggle Switch Button
              SiteStatusToggle(
                isPendingSelected: isPendingSelected,
                onToggle: (value) {
                  setState(() {
                    isPendingSelected = value;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Content
              if (isLoading)
                const LoadingStateWidget()
              else if (filteredSites.isEmpty)
                const EmptySitesState()
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredSites.length,
                  itemBuilder: (context, index) {
                    final site = filteredSites[index];
                    return SiteInfoCard(
                      site: site,
                      isPendingSelected: isPendingSelected,
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
