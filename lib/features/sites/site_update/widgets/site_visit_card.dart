import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mhpsc/core/theme/app_palette.dart';
import 'package:mhpsc/core/utils/urls.dart';

import 'site_photo_gallery.dart';

/// Card widget displaying individual site visit information
class SiteVisitCard extends StatelessWidget {
  final Map<String, dynamic> update;

  const SiteVisitCard({
    Key? key,
    required this.update,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Safe null-checking for all fields
    final project = update['project'] as Map<String, dynamic>?;
    final projectTitle = project?['title']?.toString() ?? 'No Title';
    final notes = update['notes']?.toString() ?? 'No notes provided';
    final visitDate = update['visit_date']?.toString() ?? 'No date';
    final location = update['location']?.toString() ?? 'No location';
    final createdAt = update['created_at']?.toString() ?? '';
    final photos = update['photos'];

    // Handle photos data properly
    List<dynamic> imageUrls = [];
    if (photos is List) {
      imageUrls = photos;
    } else if (photos is String) {
      try {
        final parsed = json.decode(photos);
        if (parsed is List) {
          imageUrls = parsed;
        }
      } catch (e) {
        print('Error parsing photos JSON: $e');
      }
    }

    final imageCount = imageUrls.length;

    // Format date
    String formattedDate = _formatDate(visitDate);

    // Format time
    String formattedTime = _formatTime(createdAt);

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Palette.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: Palette.cardShadow,
        border: Border.all(
          color: Palette.primary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with gradient accent
          _buildCardHeader(projectTitle, formattedDate, formattedTime),

          // Content
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Notes
                _buildNotesSection(notes),

                // Display images if available
                if (imageUrls.isNotEmpty) ...[
                  SizedBox(height: 16),
                  SitePhotoGallery(
                    imageUrls: imageUrls,
                    imageCount: imageCount,
                    baseUrl: BaseUrls.ip,
                  ),
                ],

                if (location != 'No location') ...[
                  SizedBox(height: 12),
                  _buildLocationSection(context, location),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardHeader(String projectTitle, String formattedDate, String formattedTime) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Palette.primary.withOpacity(0.08),
            Palette.accent.withOpacity(0.04),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Palette.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.business_rounded,
              color: Palette.primary,
              size: 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  projectTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: Palette.textPrimary,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Palette.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        formattedDate,
                        style: TextStyle(
                          color: Palette.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (formattedTime.isNotEmpty) ...[
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Palette.accent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.access_time, size: 12, color: Palette.accent),
                            SizedBox(width: 4),
                            Text(
                              formattedTime,
                              style: TextStyle(
                                color: Palette.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection(String notes) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.notes_outlined,
          size: 18,
          color: Palette.info,
        ),
        SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notes',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Palette.textMuted,
                ),
              ),
              SizedBox(height: 2),
              Text(
                notes,
                style: TextStyle(
                  fontSize: 14,
                  color: Palette.textSecondary,
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLocationSection(BuildContext context, String location) {
    return InkWell(
      onTap: () async {
        String queryLocation = location;
        if (location.contains('|')) {
          final parts = location.split('|');
          if (parts.length > 1) {
            queryLocation = parts[1];
          }
        }

        final Uri url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$queryLocation');
        try {
          if (await canLaunchUrl(url)) {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          } else {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          }
        } catch (e) {
          print('Error launching map: $e');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not open map: $e')),
          );
        }
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 18,
            color: Palette.primary,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              // Parse location for display
              location.contains('|') ? location.split('|')[0] : location,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 13,
                color: Colors.blue, // Hyperlink color
                decoration: TextDecoration.underline,
                decorationColor: Colors.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String visitDate) {
    if (visitDate != 'No date' && visitDate.length >= 10) {
      try {
        // Assume visitDate is yyyy-mm-dd...
        String rawDate = visitDate.substring(0, 10);
        List<String> parts = rawDate.split('-');
        if (parts.length == 3) {
          return '${parts[2]}-${parts[1]}-${parts[0]}'; // dd-mm-yyyy
        } else {
          return rawDate;
        }
      } catch (e) {
        return visitDate;
      }
    } else {
      return visitDate;
    }
  }

  String _formatTime(String createdAt) {
    if (createdAt.isNotEmpty) {
      try {
        DateTime dateTime = DateTime.parse(createdAt);
        if (!createdAt.endsWith('Z') && !createdAt.contains('+')) {
          dateTime = DateTime.utc(dateTime.year, dateTime.month, dateTime.day, dateTime.hour, dateTime.minute, dateTime.second);
        }
        final istTime = dateTime.toUtc().add(Duration(hours: 5, minutes: 30));
        String hour = istTime.hour > 12 ? (istTime.hour - 12).toString() : (istTime.hour == 0 ? '12' : istTime.hour.toString());
        String minute = istTime.minute.toString().padLeft(2, '0');
        String period = istTime.hour >= 12 ? 'PM' : 'AM';
        return '$hour:$minute $period';
      } catch(e) {
        return '';
      }
    }
    return '';
  }
}
