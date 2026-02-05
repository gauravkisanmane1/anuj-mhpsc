// // widgets/recent_updates_widgets.dart
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:mhpsc/core/theme/app_palette.dart';
// import 'package:mhpsc/core/utils/urls.dart';
//
// class RecentUpdatesList extends StatelessWidget {
//   final List<Map<String, dynamic>> recentUpdates;
//   final List<Map<String, dynamic>> allProjects;
//   final bool isPendingSelected;
//
//   const RecentUpdatesList({
//     Key? key,
//     required this.recentUpdates,
//     required this.allProjects,
//     required this.isPendingSelected,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     // Filter updates based on selected phase
//     final filteredUpdates = recentUpdates.where((update) {
//       final project = update['project'] as Map<String, dynamic>?;
//
//       if (project == null) return false;
//
//       final projectId = project['id'];
//       final matchingProject = allProjects.firstWhere(
//             (p) => p['id'] == projectId,
//         orElse: () => {},
//       );
//
//       if (matchingProject.isEmpty) return false;
//
//       final phase = matchingProject['phase']?.toString().toUpperCase() ?? 'N/A';
//
//       if (isPendingSelected) {
//         return phase == 'ONGOING';
//       } else {
//         return phase == 'COMPLETED';
//       }
//     }).toList();
//
//     final sortedUpdates = List<Map<String, dynamic>>.from(filteredUpdates);
//     sortedUpdates.sort((a, b) {
//       final dateA = a['created_at']?.toString() ?? '';
//       final dateB = b['created_at']?.toString() ?? '';
//       return dateB.compareTo(dateA); // Descending order (newest first)
//     });
//
//     if (recentUpdates.isEmpty) {
//       return EmptyStateWidget();
//     }
//
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: NeverScrollableScrollPhysics(),
//       itemCount: sortedUpdates.length,
//       itemBuilder: (context, index) {
//         final update = sortedUpdates[index];
//         return SiteVisitCard(update: update);
//       },
//     );
//   }
// }
//
// class EmptyStateWidget extends StatelessWidget {
//   const EmptyStateWidget({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
//       decoration: BoxDecoration(
//         color: Palette.cardBackground,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Palette.border),
//       ),
//       child: Column(
//         children: [
//           Container(
//             padding: EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Palette.scaffoldBackground,
//               borderRadius: BorderRadius.circular(50),
//             ),
//             child: Icon(
//               Icons.location_off_outlined,
//               size: 40,
//               color: Palette.textMuted,
//             ),
//           ),
//           SizedBox(height: 16),
//           Text(
//             'No site visits yet',
//             style: TextStyle(
//               color: Palette.textPrimary,
//               fontSize: 17,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           SizedBox(height: 4),
//           Text(
//             'Your recorded visits will appear here',
//             style: TextStyle(color: Palette.textMuted, fontSize: 14),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class SiteVisitCard extends StatelessWidget {
//   final Map<String, dynamic> update;
//
//   const SiteVisitCard({
//     Key? key,
//     required this.update,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     // Safe null-checking for all fields
//     final project = update['project'] as Map<String, dynamic>?;
//     final projectTitle = project?['title']?.toString() ?? 'No Title';
//     final notes = update['notes']?.toString() ?? 'No notes provided';
//     final visitDate = update['visit_date']?.toString() ?? 'No date';
//     final location = update['location']?.toString() ?? 'No location';
//     final createdAt = update['created_at']?.toString() ?? '';
//     final photos = update['photos'];
//
//     // Handle photos data properly
//     List<dynamic> imageUrls = [];
//     if (photos is List) {
//       imageUrls = photos;
//     } else if (photos is String) {
//       try {
//         final parsed = json.decode(photos);
//         if (parsed is List) {
//           imageUrls = parsed;
//         }
//       } catch (e) {
//         print('Error parsing photos JSON: $e');
//       }
//     }
//
//     final imageCount = imageUrls.length;
//
//     // Format date
//     String formattedDate = _formatDate(visitDate);
//
//     // Format time
//     String formattedTime = _formatTime(createdAt);
//
//     return Container(
//       margin: EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: Palette.cardBackground,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: Palette.cardShadow,
//         border: Border.all(
//           color: Palette.primary.withOpacity(0.1),
//           width: 1,
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header with gradient accent
//           _buildCardHeader(projectTitle, formattedDate, formattedTime),
//
//           // Content
//           Padding(
//             padding: EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Notes
//                 _buildNotesSection(notes),
//
//                 // Display images if available
//                 if (imageUrls.isNotEmpty) ...[
//                   SizedBox(height: 16),
//                   PhotoGallery(imageUrls: imageUrls, imageCount: imageCount),
//                 ],
//
//                 if (location != 'No location') ...[
//                   SizedBox(height: 12),
//                   _buildLocationSection(context, location),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCardHeader(String projectTitle, String formattedDate, String formattedTime) {
//     return Container(
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [
//             Palette.primary.withOpacity(0.08),
//             Palette.accent.withOpacity(0.04),
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(16),
//           topRight: Radius.circular(16),
//         ),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: Palette.primary.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(
//               Icons.business_rounded,
//               color: Palette.primary,
//               size: 20,
//             ),
//           ),
//           SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   projectTitle,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     fontWeight: FontWeight.w700,
//                     fontSize: 16,
//                     color: Palette.textPrimary,
//                   ),
//                 ),
//                 SizedBox(height: 4),
//                 Row(
//                   children: [
//                     Container(
//                       padding: EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 4,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Palette.primary.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(6),
//                       ),
//                       child: Text(
//                         formattedDate,
//                         style: TextStyle(
//                           color: Palette.primary,
//                           fontSize: 12,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                     if (formattedTime.isNotEmpty) ...[
//                       SizedBox(width: 8),
//                       Container(
//                         padding: EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Palette.accent.withOpacity(0.1),
//                           borderRadius: BorderRadius.circular(6),
//                         ),
//                         child: Row(
//                           children: [
//                             Icon(Icons.access_time, size: 12, color: Palette.accent),
//                             SizedBox(width: 4),
//                             Text(
//                               formattedTime,
//                               style: TextStyle(
//                                 color: Palette.accent,
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildNotesSection(String notes) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Icon(
//           Icons.notes_outlined,
//           size: 18,
//           color: Palette.info,
//         ),
//         SizedBox(width: 8),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'Notes',
//                 style: TextStyle(
//                   fontWeight: FontWeight.w600,
//                   fontSize: 13,
//                   color: Palette.textMuted,
//                 ),
//               ),
//               SizedBox(height: 2),
//               Text(
//                 notes,
//                 style: TextStyle(
//                   fontSize: 14,
//                   color: Palette.textSecondary,
//                   height: 1.4,
//                 ),
//                 maxLines: 3,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildLocationSection(BuildContext context, String location) {
//     return InkWell(
//       onTap: () async {
//         String queryLocation = location;
//         if (location.contains('|')) {
//           final parts = location.split('|');
//           if (parts.length > 1) {
//             queryLocation = parts[1];
//           }
//         }
//
//         final Uri url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$queryLocation');
//         try {
//           if (await canLaunchUrl(url)) {
//             await launchUrl(url, mode: LaunchMode.externalApplication);
//           } else {
//             await launchUrl(url, mode: LaunchMode.externalApplication);
//           }
//         } catch (e) {
//           print('Error launching map: $e');
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Could not open map: $e')),
//           );
//         }
//       },
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(
//             Icons.location_on_outlined,
//             size: 18,
//             color: Palette.primary,
//           ),
//           SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               // Parse location for display
//               location.contains('|') ? location.split('|')[0] : location,
//               style: TextStyle(
//                 fontWeight: FontWeight.w500,
//                 fontSize: 13,
//                 color: Colors.blue, // Hyperlink color
//                 decoration: TextDecoration.underline,
//                 decorationColor: Colors.blue,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   String _formatDate(String visitDate) {
//     if (visitDate != 'No date' && visitDate.length >= 10) {
//       try {
//         // Assume visitDate is yyyy-mm-dd...
//         String rawDate = visitDate.substring(0, 10);
//         List<String> parts = rawDate.split('-');
//         if (parts.length == 3) {
//           return '${parts[2]}-${parts[1]}-${parts[0]}'; // dd-mm-yyyy
//         } else {
//           return rawDate;
//         }
//       } catch (e) {
//         return visitDate;
//       }
//     } else {
//       return visitDate;
//     }
//   }
//
//   String _formatTime(String createdAt) {
//     if (createdAt.isNotEmpty) {
//       try {
//         DateTime dateTime = DateTime.parse(createdAt);
//         if (!createdAt.endsWith('Z') && !createdAt.contains('+')) {
//           dateTime = DateTime.utc(dateTime.year, dateTime.month, dateTime.day, dateTime.hour, dateTime.minute, dateTime.second);
//         }
//         final istTime = dateTime.toUtc().add(Duration(hours: 5, minutes: 30));
//         String hour = istTime.hour > 12 ? (istTime.hour - 12).toString() : (istTime.hour == 0 ? '12' : istTime.hour.toString());
//         String minute = istTime.minute.toString().padLeft(2, '0');
//         String period = istTime.hour >= 12 ? 'PM' : 'AM';
//         return '$hour:$minute $period';
//       } catch(e) {
//         return '';
//       }
//     }
//     return '';
//   }
// }
//
// class PhotoGallery extends StatelessWidget {
//   final List<dynamic> imageUrls;
//   final int imageCount;
//
//   const PhotoGallery({
//     Key? key,
//     required this.imageUrls,
//     required this.imageCount,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Icon(
//               Icons.photo_library_outlined,
//               size: 18,
//               color: Palette.accentOrange,
//             ),
//             SizedBox(width: 8),
//             Text(
//               'Photos ($imageCount)',
//               style: TextStyle(
//                 fontWeight: FontWeight.w600,
//                 fontSize: 13,
//                 color: Palette.textMuted,
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: 10),
//         SizedBox(
//           height: 80,
//           child: ListView.builder(
//             scrollDirection: Axis.horizontal,
//             itemCount: imageUrls.length,
//             itemBuilder: (context, imgIndex) {
//               final imageItem = imageUrls[imgIndex];
//               String imageUrl = '';
//
//               if (imageItem is Map<String, dynamic>) {
//                 imageUrl =
//                     imageItem['file']?.toString() ??
//                         imageItem['url']?.toString() ??
//                         imageItem['image']?.toString() ??
//                         imageItem['photo']?.toString() ??
//                         '';
//               }
//
//               return Container(
//                 width: 80,
//                 height: 80,
//                 margin: EdgeInsets.only(right: 10),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color: Palette.primary.withOpacity(0.2),
//                     width: 2,
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Palette.shadow,
//                       blurRadius: 4,
//                       offset: Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(10),
//                   child:
//                   imageUrl.isNotEmpty && imageUrl != 'null'
//                       ? Image.network(
//                     BaseUrls.ip + imageUrl,
//                     width: 80,
//                     height: 80,
//                     fit: BoxFit.cover,
//                     errorBuilder: (
//                         context,
//                         error,
//                         stackTrace,
//                         ) {
//                       return Container(
//                         color: Palette.scaffoldBackground,
//                         child: Center(
//                           child: Icon(
//                             Icons.broken_image_outlined,
//                             size: 28,
//                             color: Palette.textMuted,
//                           ),
//                         ),
//                       );
//                     },
//                     loadingBuilder: (
//                         context,
//                         child,
//                         loadingProgress,
//                         ) {
//                       if (loadingProgress == null)
//                         return child;
//                       return Container(
//                         color: Palette.scaffoldBackground,
//                         child: Center(
//                           child: SizedBox(
//                             width: 24,
//                             height: 24,
//                             child: CircularProgressIndicator(
//                               color: Palette.primary,
//                               strokeWidth: 2,
//                               value:
//                               loadingProgress
//                                   .expectedTotalBytes !=
//                                   null
//                                   ? loadingProgress
//                                   .cumulativeBytesLoaded /
//                                   loadingProgress
//                                       .expectedTotalBytes!
//                                   : null,
//                             ),
//                           ),
//                         ),
//                       );
//                     },
//                   )
//                       : Container(
//                     color: Palette.scaffoldBackground,
//                     child: Icon(
//                       Icons.image_outlined,
//                       size: 28,
//                       color: Palette.textMuted,
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
// }
