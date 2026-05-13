// import 'dart:convert';
// import 'dart:io';
// import 'package:url_launcher/url_launcher.dart'; // Re-added
// import 'dart:typed_data';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:mhpsc/core/utils/urls.dart';
// import 'package:mhpsc/core/theme/app_palette.dart';
// import '../../../core/utils/token_manager.dart';
// import 'widgets /site_update_widgets.dart';
// import 'widgets /recent_updates_widgets.dart';
//
// class SiteUpdatesScreen extends StatefulWidget {
//   @override
//   _SiteUpdatesScreenState createState() => _SiteUpdatesScreenState();
// }
//
// class _SiteUpdatesScreenState extends State<SiteUpdatesScreen> {
//   final TextEditingController _descriptionController = TextEditingController();
//
//   // Pending/Completed Filter State
//   bool isPendingSelected = true;
//
//   String? selectedProject = 'Select Project';
//   String? selectedProjectPhase; // Store the phase of selected project
//
//   List<String> regions = ['Select Region'];
//   Map<String, int> regionIdMap = {};
//   Map<String, List<String>> districtMap = {};
//   Map<String, int> districtIdMap = {};
//   Map<String, List<Map<String, dynamic>>> projectMap = {};
//
//   List<XFile> selectedImages = [];
//   bool isLoading = true;
//   bool isLoadingDistricts = false;
//   bool isLoadingProjects = false;
//   String selectedDate = 'Date';
//   String currentLocation = 'Getting location...';
//   bool isGettingLocation = false;
//   List<Map<String, dynamic>> allProjects = [];
//
//   List<Map<String, dynamic>> recentUpdates = [];
//   final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
//   GlobalKey<RefreshIndicatorState>();
//
//   // Store the user ID globally
//   String? _userId;
//
//   @override
//   void initState() {
//     super.initState();
//     _initializeUserId();
//   }
//
//   // Initialize user ID before loading data
//   Future<void> _initializeUserId() async {
//     try {
//       _userId = await TokenManager.getId();
//       print("User ID initialized: $_userId");
//       await _loadInitialData();
//     } catch (e) {
//       print("Error initializing user ID: $e");
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//
//   // Load all initial data
//   // Fix the _loadInitialData method
//   Future<void> _loadInitialData() async {
//     if (_userId == null) {
//       print("User ID is null, skipping data load");
//       setState(() {
//         isLoading = false;
//       });
//       return;
//     }
//
//     setState(() {
//       isLoading = true;
//     });
//
//     try {
//       await Future.wait([
//         _fetchProjects(),
//         _fetchRecentUpdates(),
//         _getCurrentLocation(),
//       ], eagerError: true);
//     } catch (e) {
//       print('Error loading initial data: $e');
//       // Show error but don't keep loading
//     } finally {
//       // Always set loading to false, even if there's an error
//       if (mounted) {
//         setState(() {
//           isLoading = false;
//         });
//       }
//     }
//   }
//
//   Future<void> _refreshAllData() async {
//     if (_userId == null) {
//       await _initializeUserId();
//       return;
//     }
//
//     try {
//       await Future.wait([
//         _fetchProjects(), // Changed from _fetchRegions()
//         _fetchRecentUpdates(),
//         _getCurrentLocation(),
//       ]);
//     } catch (e) {
//       print('Error refreshing data: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error refreshing data'),
//           backgroundColor: Palette.error,
//         ),
//       );
//     }
//   }
//
//   // Function to get current location
//   Future<void> _getCurrentLocation() async {
//     setState(() {
//       isGettingLocation = true;
//     });
//
//     try {
//       bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!serviceEnabled) {
//         setState(() {
//           isGettingLocation = false;
//         });
//         return;
//       }
//
//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.denied) {
//           setState(() {
//             isGettingLocation = false;
//           });
//           return;
//         }
//       }
//
//       if (permission == LocationPermission.deniedForever) {
//         setState(() {
//           isGettingLocation = false;
//         });
//         return;
//       }
//
//       Position position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//       );
//
//       List<Placemark> placemarks = await placemarkFromCoordinates(
//         position.latitude,
//         position.longitude,
//       );
//
//       Placemark placemark = placemarks.first;
//
//
//       // Construct a more robust address string
//       List<String> addressParts = [];
//       if (placemark.name != null && placemark.name!.isNotEmpty) addressParts.add(placemark.name!);
//       if (placemark.subLocality != null && placemark.subLocality!.isNotEmpty) addressParts.add(placemark.subLocality!);
//       if (placemark.locality != null && placemark.locality!.isNotEmpty) addressParts.add(placemark.locality!);
//       if (placemark.administrativeArea != null && placemark.administrativeArea!.isNotEmpty) addressParts.add(placemark.administrativeArea!);
//       if (placemark.postalCode != null && placemark.postalCode!.isNotEmpty) addressParts.add(placemark.postalCode!);
//
//
//       // Remove duplicates and join
//       String address = addressParts.toSet().join(', ');
//
//       if (address.isEmpty) {
//         address = "Unknown Location";
//       }
//
//       // Store as Composite String: Address|Lat,Long
//       String compositeLocation = '$address|${position.latitude},${position.longitude}';
//
//       print('DEBUG: Generated composite location: $compositeLocation');
//
//       setState(() {
//         currentLocation = compositeLocation;
//         isGettingLocation = false;
//       });
//     } catch (e) {
//       print('Location error: $e');
//       setState(() {
//         currentLocation = 'Error getting location';
//         isGettingLocation = false;
//       });
//     }
//   }
//
//   Future<void> _fetchProjects() async {
//     if (_userId == null) {
//       print("User ID is null, cannot fetch projects");
//       return;
//     }
//
//     setState(() {
//       isLoading = true;
//     });
//
//     var headers = {
//       'accept': 'application/json',
//       'X-CSRFTOKEN': 'WrtiuiGWdDacC5OceFJN0umbssx646Ah',
//     };
//     print("*********************************************");
//     print('${BaseUrls.getProjects}?auth_id=$_userId');
//
//     try {
//       var request = http.Request(
//         'GET',
//         Uri.parse(
//           '${BaseUrls.getProjects}?auth_id=$_userId',
//         ), // You'll need to create this endpoint or use existing one
//       );
//
//       request.headers.addAll(headers);
//
//       http.StreamedResponse response = await request.send();
//       String body = await response.stream.bytesToString();
//
//       print("Projects API Response Status Code: ${response.statusCode}");
//       print("Projects API Response Body: $body");
//
//       if (response.statusCode == 200) {
//         final data = json.decode(body);
//         List<Map<String, dynamic>> projects = [];
//
//         if (data['data'] != null && data['data']['Project'] != null) {
//           projects =
//               (data['data']['Project'] as List).map((project) {
//                 return {
//                   'id': project['id'],
//                   'title': project['title'] ?? 'N/A',
//                   'phase': project['phase'] ?? 'N/A',
//                 };
//               }).toList();
//         }
//
//         setState(() {
//           selectedProject = 'Select Project';
//           selectedProjectPhase = null;
//           // Store projects in a simple list instead of map
//           // You'll need to add a variable: List<Map<String, dynamic>> allProjects = [];
//           allProjects = projects;
//         });
//       }
//     } catch (e) {
//       print('Projects API exception: $e');
//     } finally {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//
//   Future<void> _selectDate(BuildContext context) async {
//     final DateTime? picked = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//
//     if (picked != null) {
//       setState(() {
//         selectedDate =
//         "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
//       });
//     }
//   }
//
//   // Function to pick images based on project phase
//   void _addImage() async {
//     // Check if project is selected
//     if (selectedProject == null ||
//         selectedProject == 'Select Project' ||
//         selectedProjectPhase == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Please select a project first'),
//           backgroundColor: Palette.error,
//         ),
//       );
//       return;
//     }
//
//     // Check if already at limit
//     if (selectedImages.length >= 6) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Maximum 6 photos allowed'),
//           backgroundColor: Palette.error,
//         ),
//       );
//       return;
//     }
//
//     final ImagePicker picker = ImagePicker();
//     final remainingSlots = 6 - selectedImages.length;
//
//     try {
//       if (selectedProjectPhase == 'ONGOING') {
//         // For ONGOING projects - use camera (multiple times)
//         final XFile? pickedFile = await picker.pickImage(
//           source: ImageSource.camera,
//           maxWidth: 1920,
//           maxHeight: 1080,
//           imageQuality: 80,
//         );
//
//         if (pickedFile != null) {
//           setState(() {
//             selectedImages.add(pickedFile);
//           });
//
//           // If there are remaining slots, ask if user wants to add more
//           if (selectedImages.length < 6) {
//             _showAddMoreDialog();
//           }
//         }
//       } else if (selectedProjectPhase == 'COMPLETED') {
//         final List<XFile>? pickedFiles = await picker.pickMultiImage(
//           maxWidth: 1920,
//           maxHeight: 1080,
//           imageQuality: 80,
//         );
//
//         if (pickedFiles != null && pickedFiles.isNotEmpty) {
//           final filesToAdd = pickedFiles.take(remainingSlots).toList();
//           setState(() {
//             selectedImages.addAll(filesToAdd);
//           });
//
//           if (pickedFiles.length > remainingSlots) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text(
//                   'Only ${remainingSlots} photo(s) added. Maximum 6 photos allowed.',
//                 ),
//                 backgroundColor: Palette.warning,
//               ),
//             );
//           }
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Unable to determine project phase'),
//             backgroundColor: Palette.error,
//           ),
//         );
//       }
//     } catch (e) {
//       print('Error picking images: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error selecting images: $e'),
//           backgroundColor: Palette.error,
//         ),
//       );
//     }
//   }
//
//   // Show dialog to add more photos (for ONGOING projects)
//   void _showAddMoreDialog() {
//     if (selectedImages.length >= 6) return;
//
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           title: Text(
//             'Add More Photos?',
//             style: TextStyle(
//               fontWeight: FontWeight.w600,
//               color: Palette.textPrimary,
//             ),
//           ),
//           content: Text(
//             'You can add ${6 - selectedImages.length} more photo(s).',
//             style: TextStyle(color: Palette.textSecondary),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: Text(
//                 'Done',
//                 style: TextStyle(color: Palette.textSecondary),
//               ),
//             ),
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 _addImage(); // Recursively call to add more
//               },
//               child: Text(
//                 'Add More',
//                 style: TextStyle(
//                   color: Palette.primary,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   // Function to submit the form with POST API
//   Future<void> _submitUpdate() async {
//     // Check if user ID is available
//     if (_userId == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('User not authenticated. Please login again.'),
//           backgroundColor: Palette.error,
//         ),
//       );
//       await _initializeUserId();
//       return;
//     }
//
//     // Check if images are selected
//     if (selectedImages.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Please select at least one image'),
//           backgroundColor: Palette.error,
//         ),
//       );
//       return;
//     }
//
//     // Check if date is selected
//     // Check if date is selected (Only for Pending)
//     if (isPendingSelected && selectedDate == 'Date') {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Please select a date'),
//           backgroundColor: Palette.error,
//         ),
//       );
//       return;
//     }
//
//     // Check if location is obtained
//     if (currentLocation.isEmpty ||
//         currentLocation == 'Getting location...' ||
//         currentLocation.contains('Error')) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Please wait for location to be fetched'),
//           backgroundColor: Palette.error,
//         ),
//       );
//       return;
//     }
//
//     // Check if project is selected
//     if (selectedProject == null ||
//         selectedProject!.isEmpty ||
//         selectedProject == 'All Projects') {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Please select a project'),
//           backgroundColor: Palette.error,
//         ),
//       );
//       return;
//     }
//
//     setState(() {
//       isLoading = true;
//     });
//
//     try {
//       // Check location permission first
//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied ||
//           permission == LocationPermission.deniedForever) {
//         _requestLocationPermission(context);
//         setState(() {
//           isLoading = false;
//         });
//         return;
//       }
//
//       // Get user ID
//       final fetchedUserId = await TokenManager.getId();
//
//       // Create multipart request
//       var request = http.MultipartRequest(
//         'POST',
//         Uri.parse('${BaseUrls.addSiteVisit}'),
//       );
//
//       // Add headers if required
//       request.headers.addAll({
//         'accept': 'application/json',
//         'X-CSRFTOKEN': 'WrtiuiGWdDacC5OceFJN0umbssx646Ah',
//       });
//
//       // Add fields
//       final String finalDate = isPendingSelected ? selectedDate : DateTime.now().toString().split(' ')[0];
//       final String finalNotes = isPendingSelected ? _descriptionController.text.trim() : 'Completed Site Visit Update';
//
//       request.fields.addAll({
//         'visit_date': finalDate,
//         'notes': finalNotes,
//         'location': currentLocation,
//         'created_by': fetchedUserId.toString(),
//         'project': selectedProject.toString(),
//         'visited_by': fetchedUserId.toString(),
//       });
//
//       // Debug prints
//       print("--------- REQUEST DEBUG ---------");
//       print("Request URL: ${request.url}");
//       print("Request Fields: ${jsonEncode(request.fields)}");
//
//       // Add images
//       for (int i = 0; i < selectedImages.length; i++) {
//         print("Adding image: ${selectedImages[i].path}");
//         var imageFile = await http.MultipartFile.fromPath(
//           'photos',
//           selectedImages[i].path,
//         );
//         request.files.add(imageFile);
//       }
//       print("---------------------------------");
//
//       // Send request
//       final streamedResponse = await request.send();
//
//       // Read response
//       final responseBody = await streamedResponse.stream.bytesToString();
//
//       print("--------- RESPONSE DEBUG ---------");
//       print("Status Code: ${streamedResponse.statusCode}");
//       print("Response Body: $responseBody");
//       print("----------------------------------");
//
//       // Handle response
//       if (streamedResponse.statusCode == 200) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Site visit added successfully!'),
//             backgroundColor: Palette.success,
//           ),
//         );
//
//         // Clear form
//         _descriptionController.clear();
//         setState(() {
//           selectedImages.clear();
//           selectedDate = 'Date';
//         });
//
//         Navigator.pushNamedAndRemoveUntil(
//           context,
//           '/dashboard',
//               (route) => false,
//           arguments: true, // Pass refresh flag as argument
//         );
//
//         // Immediately refresh all data
//         await _refreshAllData();
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               'Failed to add site visit: ${streamedResponse.statusCode}',
//             ),
//             backgroundColor: Palette.error,
//           ),
//         );
//       }
//     } catch (e) {
//       print('API Exception: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e'), backgroundColor: Palette.error),
//       );
//     } finally {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//
//   void _requestLocationPermission(BuildContext context) {
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       // Check location permission
//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.denied) {
//           // Permission denied, you can show a dialog or snackbar if needed
//           print('Location permission denied');
//         }
//       }
//
//       if (permission == LocationPermission.deniedForever) {
//         // Permission permanently denied, you can show a dialog or snackbar if needed
//         print('Location permission permanently denied');
//       }
//
//       // If permission is granted, get the current location
//       if (permission == LocationPermission.whileInUse ||
//           permission == LocationPermission.always) {
//         try {
//           Position position = await Geolocator.getCurrentPosition(
//             desiredAccuracy: LocationAccuracy.high,
//           );
//           print(
//             'Location obtained: ${position.latitude}, ${position.longitude}',
//           );
//         } catch (e) {
//           print('Error getting location: $e');
//         }
//       }
//     });
//   }
//
//   // Add this method to debug the photo data structure
//   void _debugPhotoStructure() {
//     if (recentUpdates.isNotEmpty) {
//       print('=== DEBUG: Photo Structure Analysis ===');
//       for (int i = 0; i < recentUpdates.length; i++) {
//         final update = recentUpdates[i];
//         final photos = update['photos'];
//         print('Update $i photos type: ${photos.runtimeType}');
//         print('Update $i photos: $photos');
//
//         if (photos is List && photos.isNotEmpty) {
//           for (int j = 0; j < photos.length; j++) {
//             final photo = photos[j];
//             print('  Photo $j type: ${photo.runtimeType}');
//             print('  Photo $j: $photo');
//           }
//         }
//         print('---');
//       }
//       print('=== END DEBUG ===');
//     }
//   }
//
//   Future<void> _fetchRecentUpdates() async {
//     if (_userId == null) {
//       print("User ID is null, cannot fetch recent updates");
//       return;
//     }
//
//     try {
//       print("Fetching updates with User ID: $_userId");
//
//       var headers = {
//         'accept': 'application/json',
//         'X-CSRFTOKEN': 'WrtiuiGWdDacC5OceFJN0umbssx646Ah',
//       };
//
//       // ADD auth_id to the URL
//       var request = http.Request(
//         'GET',
//         Uri.parse(
//           '${BaseUrls.getSiteVisitByVisitId}?visited_by_id=$_userId&auth_id=$_userId',
//         ),
//       );
//
//       request.headers.addAll(headers);
//
//       http.StreamedResponse response = await request.send();
//       String responseBody = await response.stream.bytesToString();
//
//       print("--------- GET SITE VISITS DEBUG ---------");
//       print("Status Code: ${response.statusCode}");
//       print("Request URL with auth_id: ${request.url}");
//       print("Response Body: $responseBody");
//       print("----------------------------------------");
//
//       if (response.statusCode == 200) {
//         final data = json.decode(responseBody);
//
//         if (data['data'] != null && data['data']['SiteVisit'] != null) {
//           List<Map<String, dynamic>> apiUpdates =
//           (data['data']['SiteVisit'] as List).map((item) {
//             return {
//               'id': item['id'] ?? 'N/A',
//               'visit_date': item['visit_date'] ?? 'N/A',
//               'notes': item['notes'] ?? 'N/A',
//               'location': item['location'] ?? 'N/A',
//               'project': item['project'] ?? {},
//               'photos': item['photos'] ?? [],
//               'created_by': item['created_by'] ?? {},
//               'created_at': item['created_at'] ?? '',
//             };
//           }).toList();
//
//           apiUpdates.sort((a, b) {
//             String dateA = a['visit_date']?.toString() ?? '';
//             String dateB = b['visit_date']?.toString() ?? '';
//             return dateB.compareTo(dateA);
//           });
//
//           setState(() {
//             recentUpdates = apiUpdates;
//           });
//
//           // Debug the photo structure
//           _debugPhotoStructure();
//           print("Parsed ${recentUpdates.length} updates successfully");
//         }
//       }
//     } catch (e) {
//       print('Exception fetching site visits: $e');
//       setState(() {
//         recentUpdates = [];
//       });
//     }
//   }
//
//   // Helper to get counts
//   int _getOngoingCount() {
//     int count = 0;
//     for (var update in recentUpdates) {
//       final project = update['project'];
//       String phase = 'N/A';
//
//       if (project != null && project['id'] != null) {
//         final fullProject = allProjects.firstWhere(
//               (p) => p['id'].toString() == project['id'].toString(),
//           orElse: () => {},
//         );
//         if (fullProject.isNotEmpty) {
//           phase = fullProject['phase']?.toString().toUpperCase() ?? 'N/A';
//         } else {
//           phase = project['phase']?.toString().toUpperCase() ?? 'N/A';
//         }
//       }
//
//       if (phase == 'ONGOING') {
//         count++;
//       }
//     }
//     return count;
//   }
//
//   int _getCompletedCount() {
//     int count = 0;
//     for (var update in recentUpdates) {
//       final project = update['project'];
//       String phase = 'N/A';
//
//       if (project != null && project['id'] != null) {
//         final fullProject = allProjects.firstWhere(
//               (p) => p['id'].toString() == project['id'].toString(),
//           orElse: () => {},
//         );
//         if (fullProject.isNotEmpty) {
//           phase = fullProject['phase']?.toString().toUpperCase() ?? 'N/A';
//         } else {
//           phase = project['phase']?.toString().toUpperCase() ?? 'N/A';
//         }
//       }
//
//       if (phase == 'COMPLETED') {
//         count++;
//       }
//     }
//     return count;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       top: false,
//       bottom: true,
//       child: Scaffold(
//         backgroundColor: Palette.scaffoldBackground,
//         appBar: AppBar(
//           title: Text(
//             'Add Site Visits',
//             style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.5),
//           ),
//           centerTitle: true,
//           backgroundColor: Colors.transparent,
//           foregroundColor: Palette.textLight,
//           elevation: 0,
//           flexibleSpace: Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Palette.primaryDark, Palette.primaryLight],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//             ),
//           ),
//           actions: [
//             Container(
//               margin: EdgeInsets.only(right: 12),
//               child: Icon(
//                 Icons.location_on,
//                 color: Palette.textLight.withOpacity(0.9),
//               ),
//             ),
//           ],
//         ),
//         body:
//         isLoading
//             ? Center(
//           child: CircularProgressIndicator(color: Palette.primary),
//         )
//             : RefreshIndicator(
//           key: _refreshIndicatorKey,
//           onRefresh: _refreshAllData,
//           color: Palette.primary,
//           child: SingleChildScrollView(
//             physics: AlwaysScrollableScrollPhysics(),
//             padding: EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Form Container
//                 Container(
//                   padding: EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: Palette.cardBackground,
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: Palette.elevatedShadow,
//                     border: Border.all(
//                       color: Palette.primary.withOpacity(0.1),
//                       width: 1,
//                     ),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Form Header
//                       Row(
//                         children: [
//                           Container(
//                             padding: EdgeInsets.all(10),
//                             decoration: BoxDecoration(
//                               gradient: LinearGradient(
//                                 colors: [
//                                   Palette.primary.withOpacity(0.15),
//                                   Palette.accent.withOpacity(0.1),
//                                 ],
//                                 begin: Alignment.topLeft,
//                                 end: Alignment.bottomRight,
//                               ),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Icon(
//                               Icons.edit_location_alt,
//                               color: Palette.primary,
//                               size: 24,
//                             ),
//                           ),
//                           SizedBox(width: 12),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment:
//                               CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'Site Visit Details',
//                                   style: TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.w700,
//                                     color: Palette.textPrimary,
//                                   ),
//                                 ),
//                                 Text(
//                                   'Fill in the information below',
//                                   style: TextStyle(
//                                     fontSize: 13,
//                                     color: Palette.textMuted,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//
//                       SizedBox(height: 20),
//                       Divider(color: Palette.divider, height: 1),
//                       SizedBox(height: 20),
//
//
//
//                       // Toggle Switch for Pending/Completed
//                       ToggleSwitchWidget(
//                         isPendingSelected: isPendingSelected,
//                         onToggle: (value) {
//                           setState(() {
//                             isPendingSelected = value;
//                           });
//                         },
//                         onResetSelection: () {
//                           setState(() {
//                             selectedProject = 'Select Project';
//                             selectedProjectPhase = null;
//                             selectedImages.clear();
//                           });
//                         },
//                       ),
//                       SizedBox(height: 20),
//
//                       // Remove all region and district related UI sections
//
//                       // Keep only this project selection section:
//                       SectionLabel(
//                         label: 'Select Project',
//                         icon: Icons.work_outline,
//                         isRequired: true,
//                       ),
//                       Container(
//                         width: double.infinity,
//                         padding: EdgeInsets.symmetric(
//                           horizontal: 14,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Palette.scaffoldBackground,
//                           border: Border.all(
//                             color: Palette.border,
//                             width: 1.5,
//                           ),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: DropdownButtonHideUnderline(
//                           child: DropdownButton<String?>(
//                             value: selectedProject,
//                             isExpanded: true,
//                             icon: Container(
//                               padding: EdgeInsets.all(4),
//                               decoration: BoxDecoration(
//                                 color: Palette.primary.withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(6),
//                               ),
//                               child: Icon(
//                                 Icons.keyboard_arrow_down_rounded,
//                                 color: Palette.primary,
//                                 size: 20,
//                               ),
//                             ),
//                             onChanged: (newValue) {
//                               setState(() {
//                                 selectedProject = newValue;
//                                 // Find and store the phase of selected project
//                                 if (newValue != null &&
//                                     newValue != 'Select Project') {
//                                   final project = allProjects
//                                       .firstWhere(
//                                         (p) =>
//                                     p['id'].toString() ==
//                                         newValue,
//                                     orElse: () => {'phase': 'N/A'},
//                                   );
//                                   selectedProjectPhase =
//                                       project['phase']
//                                           ?.toString()
//                                           .toUpperCase();
//                                   // Clear images when project changes
//                                   selectedImages.clear();
//                                 } else {
//                                   selectedProjectPhase = null;
//                                   selectedImages.clear();
//                                 }
//                               });
//                             },
//                             items: [
//                               DropdownMenuItem<String?>(
//                                 value: 'Select Project',
//                                 child: Text(
//                                   'Select Project',
//                                   style: TextStyle(
//                                     fontSize: 15,
//                                     color:
//                                     selectedProject ==
//                                         'Select Project'
//                                         ? Palette.textSecondary
//                                         .withOpacity(0.7)
//                                         : Palette.textSecondary,
//                                     fontWeight: FontWeight.w500,
//                                     fontStyle:
//                                     selectedProject ==
//                                         'Select Project'
//                                         ? FontStyle.italic
//                                         : FontStyle.normal,
//                                   ),
//                                 ),
//                               ),
//                               ...allProjects
//                                   .where((project) {
//                                 final phase = project['phase']?.toString().toUpperCase() ?? 'N/A';
//                                 if (isPendingSelected) {
//                                   return phase == 'ONGOING';
//                                 } else {
//                                   return phase == 'COMPLETED';
//                                 }
//                               })
//                                   .map<
//                                   DropdownMenuItem<String?>
//                               >((project) {
//                                 return DropdownMenuItem<String?>(
//                                   value: project['id'].toString(),
//                                   child: Padding(
//                                     padding: const EdgeInsets.symmetric(
//                                       vertical: 6,
//                                     ),
//                                     child: Text(
//                                       project['title'],
//                                       maxLines: 3,
//                                       overflow: TextOverflow.ellipsis,
//                                       style: TextStyle(
//                                         fontSize: 13,
//                                         color: Palette.textSecondary,
//                                         fontWeight: FontWeight.w500,
//                                         height: 1.3,
//                                       ),
//                                     ),
//                                   ),
//                                 );
//                               }).toList(),
//                             ],
//                           ),
//                         ),
//                       ),
//                       SizedBox(height: 16),
//
//                       SizedBox(height: 16),
//
//                       // Date Selection (Only for Pending)
//                       if (isPendingSelected) ...[
//                         SectionLabel(
//                           label: 'Visit Date',
//                           icon: Icons.calendar_month_outlined,
//                           isRequired: true,
//                         ),
//                         GestureDetector(
//                           onTap: () => _selectDate(context),
//                           child: Container(
//                             width: double.infinity,
//                             padding: EdgeInsets.symmetric(
//                               horizontal: 14,
//                               vertical: 14,
//                             ),
//                             decoration: BoxDecoration(
//                               color: Palette.scaffoldBackground,
//                               border: Border.all(
//                                 color: Palette.border,
//                                 width: 1.5,
//                               ),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Row(
//                               children: [
//                                 Container(
//                                   padding: EdgeInsets.all(8),
//                                   decoration: BoxDecoration(
//                                     color: Palette.primary.withOpacity(
//                                       0.1,
//                                     ),
//                                     borderRadius: BorderRadius.circular(
//                                       8,
//                                     ),
//                                   ),
//                                   child: Icon(
//                                     Icons.calendar_today_rounded,
//                                     color: Palette.primary,
//                                     size: 18,
//                                   ),
//                                 ),
//                                 SizedBox(width: 12),
//                                 Expanded(
//                                   child: Text(
//                                     selectedDate == 'Date'
//                                         ? 'Select visit date'
//                                         : selectedDate,
//                                     style: TextStyle(
//                                       fontSize: 15,
//                                       color:
//                                       selectedDate == 'Date'
//                                           ? Palette.textMuted
//                                           : Palette.textPrimary,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ),
//                                 Icon(
//                                   Icons.chevron_right_rounded,
//                                   color: Palette.textMuted,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 20),
//                       ],
//
//                       // Notes (Only for Pending)
//                       if (isPendingSelected) ...[
//                         SectionLabel(
//                           label: 'Notes',
//                           icon: Icons.notes_outlined,
//                           isRequired: false,
//                         ),
//                         TextField(
//                           controller: _descriptionController,
//                           maxLines: 4,
//                           style: TextStyle(
//                             fontSize: 15,
//                             color: Palette.textPrimary,
//                           ),
//                           decoration: InputDecoration(
//                             hintText:
//                             'Enter detailed description of the site...',
//                             hintStyle: TextStyle(
//                               color: Palette.textMuted,
//                               fontSize: 15,
//                             ),
//                             filled: true,
//                             fillColor: Palette.scaffoldBackground,
//                             contentPadding: EdgeInsets.all(16),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                               borderSide: BorderSide(
//                                 color: Palette.border,
//                                 width: 1.5,
//                               ),
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                               borderSide: BorderSide(
//                                 color: Palette.border,
//                                 width: 1.5,
//                               ),
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                               borderSide: BorderSide(
//                                 color: Palette.primary,
//                                 width: 2,
//                               ),
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: 20),
//                       ],
//                       SizedBox(height: 20),
//
//                       // Images Section
//                       SectionLabel(
//                         label: 'Site Photos',
//                         icon: Icons.photo_library_outlined,
//                         isRequired: false,
//                       ),
//                       GestureDetector(
//                         onTap: _addImage,
//                         child: Container(
//                           width: double.infinity,
//                           padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(
//                               colors: [
//                                 Palette.primary.withOpacity(0.08),
//                                 Palette.accent.withOpacity(0.05),
//                               ],
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                             ),
//                             border: Border.all(
//                               color: Palette.primary.withOpacity(0.3),
//                               width: 2,
//                               style: BorderStyle.solid,
//                             ),
//                             borderRadius: BorderRadius.circular(16),
//                           ),
//                           child: Column(
//                             mainAxisSize: MainAxisSize.min,
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Container(
//                                 padding: EdgeInsets.all(10),
//                                 decoration: BoxDecoration(
//                                   color: Palette.primary.withOpacity(
//                                     0.1,
//                                   ),
//                                   borderRadius: BorderRadius.circular(
//                                     50,
//                                   ),
//                                 ),
//                                 child: Icon(
//                                   selectedProjectPhase == 'ONGOING'
//                                       ? Icons.camera_alt_rounded
//                                       : selectedProjectPhase ==
//                                       'COMPLETED'
//                                       ? Icons.photo_library_rounded
//                                       : Icons.add_a_photo_rounded,
//                                   size: 28,
//                                   color: Palette.primary,
//                                 ),
//                               ),
//                               SizedBox(height: 8),
//                               Text(
//                                 selectedProjectPhase == 'ONGOING'
//                                     ? 'Tap to take photos'
//                                     : selectedProjectPhase ==
//                                     'COMPLETED'
//                                     ? 'Tap to select photos'
//                                     : 'Tap to add photos',
//                                 style: TextStyle(
//                                   color: Palette.primary,
//                                   fontSize: 15,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                               SizedBox(height: 4),
//                               Text(
//                                 selectedProjectPhase == 'ONGOING'
//                                     ? 'Take photos using camera (Max 6)'
//                                     : selectedProjectPhase ==
//                                     'COMPLETED'
//                                     ? 'Select images from gallery (Max 6)'
//                                     : 'Select a project first',
//                                 style: TextStyle(
//                                   color: Palette.textMuted,
//                                   fontSize: 12,
//                                 ),
//                               ),
//                               if (selectedImages.isNotEmpty) ...[
//                                 SizedBox(height: 4),
//                                 Text(
//                                   '${selectedImages.length}/6 photos selected',
//                                   style: TextStyle(
//                                     color: Palette.primary,
//                                     fontSize: 11,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ],
//                             ],
//                           ),
//                         ),
//                       ),
//
//                       if (selectedImages.isNotEmpty) ...[
//                         SizedBox(height: 16),
//                         Wrap(
//                           spacing: 8,
//                           runSpacing: 8,
//                           children:
//                           selectedImages.asMap().entries.map((
//                               entry,
//                               ) {
//                             final index = entry.key;
//                             final image = entry.value;
//                             return Stack(
//                               children: [
//                                 Container(
//                                   width: 80,
//                                   height: 80,
//                                   decoration: BoxDecoration(
//                                     borderRadius:
//                                     BorderRadius.circular(8),
//                                     border: Border.all(
//                                       color: Palette.border,
//                                     ),
//                                   ),
//                                   child: ClipRRect(
//                                     borderRadius:
//                                     BorderRadius.circular(8),
//                                     child: FutureBuilder<Uint8List>(
//                                       future: image.readAsBytes(),
//                                       builder: (context, snapshot) {
//                                         if (snapshot.hasData &&
//                                             snapshot.data != null) {
//                                           return Image.memory(
//                                             snapshot.data!,
//                                             width: 80,
//                                             height: 80,
//                                             fit: BoxFit.cover,
//                                           );
//                                         } else {
//                                           return Container(
//                                             color:
//                                             Palette
//                                                 .scaffoldBackground,
//                                             child: Icon(
//                                               Icons.image,
//                                               size: 40,
//                                               color:
//                                               Palette.textMuted,
//                                             ),
//                                           );
//                                         }
//                                       },
//                                     ),
//                                   ),
//                                 ),
//                                 Positioned(
//                                   top: -8,
//                                   right: -8,
//                                   child: IconButton(
//                                     icon: Icon(
//                                       Icons.remove_circle,
//                                       color: Palette.error,
//                                     ),
//                                     onPressed: () {
//                                       setState(() {
//                                         selectedImages.removeAt(
//                                           index,
//                                         );
//                                       });
//                                     },
//                                   ),
//                                 ),
//                               ],
//                             );
//                           }).toList(),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//                 SizedBox(height: 24),
//
//                 // Submit Button
//                 Container(
//                   width: double.infinity,
//                   height: 56,
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors:
//                       isLoading
//                           ? [Palette.textMuted, Palette.textMuted]
//                           : [Palette.primary, Palette.primaryLight],
//                       begin: Alignment.centerLeft,
//                       end: Alignment.centerRight,
//                     ),
//                     borderRadius: BorderRadius.circular(16),
//                     boxShadow:
//                     isLoading
//                         ? []
//                         : [
//                       BoxShadow(
//                         color: Palette.primary.withOpacity(0.4),
//                         blurRadius: 12,
//                         offset: Offset(0, 6),
//                       ),
//                     ],
//                   ),
//                   child: Material(
//                     color: Colors.transparent,
//                     child: InkWell(
//                       onTap:
//                       isLoading
//                           ? null
//                           : () async {
//                         if (_userId == null) {
//                           ScaffoldMessenger.of(
//                             context,
//                           ).showSnackBar(
//                             SnackBar(
//                               content: Text(
//                                 'User not authenticated',
//                               ),
//                               backgroundColor: Palette.error,
//                             ),
//                           );
//                           return;
//                         }
//
//                         LocationPermission permission =
//                         await Geolocator.checkPermission();
//                         if (permission ==
//                             LocationPermission.denied ||
//                             permission ==
//                                 LocationPermission
//                                     .deniedForever) {
//                           _requestLocationPermission(context);
//                         } else {
//                           await _submitUpdate();
//                         }
//                       },
//                       borderRadius: BorderRadius.circular(16),
//                       child: Center(
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             if (isLoading)
//                               SizedBox(
//                                 width: 22,
//                                 height: 22,
//                                 child: CircularProgressIndicator(
//                                   strokeWidth: 2.5,
//                                   color: Palette.textLight,
//                                 ),
//                               )
//                             else
//                               Icon(
//                                 Icons.add_location_alt_rounded,
//                                 color: Palette.textLight,
//                                 size: 24,
//                               ),
//                             SizedBox(width: 12),
//                             Text(
//                               isLoading
//                                   ? 'Submitting...'
//                                   : (isPendingSelected ? 'Add Site Visit' : 'Upload Photo'),
//                               style: TextStyle(
//                                 fontSize: 17,
//                                 fontWeight: FontWeight.w700,
//                                 color: Palette.textLight,
//                                 letterSpacing: 0.5,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 SizedBox(height: 28),
//
//                 // Recent Updates Section Header
//                 Container(
//                   padding: EdgeInsets.symmetric(horizontal: 4),
//                   child: Row(
//                     children: [
//                       Container(
//                         padding: EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             colors: [
//                               Palette.primary.withOpacity(0.15),
//                               Palette.accent.withOpacity(0.08),
//                             ],
//                             begin: Alignment.topLeft,
//                             end: Alignment.bottomRight,
//                           ),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Icon(
//                           Icons.history_rounded,
//                           color: Palette.primary,
//                           size: 22,
//                         ),
//                       ),
//                       SizedBox(width: 12),
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             isPendingSelected ? 'Recent Site Visits' : 'Completed Projects',
//                             style: TextStyle(
//                               fontSize: 20,
//                               fontWeight: FontWeight.w700,
//                               color: Palette.textPrimary,
//                             ),
//                           ),
//                           if (isPendingSelected)
//                             Text(
//                               '${_getOngoingCount()} visits recorded',
//                               style: TextStyle(
//                                 fontSize: 13,
//                                 color: Palette.textMuted,
//                               ),
//                             ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//                 SizedBox(height: 16),
//
//                 RecentUpdatesList(
//                   recentUpdates: recentUpdates,
//                   allProjects: allProjects,
//                   isPendingSelected: isPendingSelected,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }




import 'dart:convert';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart'; // Re-added
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:mhpsc/core/utils/urls.dart';
import 'package:mhpsc/core/theme/app_palette.dart';
import '../../../core/utils/token_manager.dart';
import 'widgets /site_update_widgets.dart';
import 'widgets /recent_updates_widgets.dart';

class SiteUpdatesScreen extends StatefulWidget {
  @override
  _SiteUpdatesScreenState createState() => _SiteUpdatesScreenState();
}

class _SiteUpdatesScreenState extends State<SiteUpdatesScreen> {
  final TextEditingController _descriptionController = TextEditingController();

  // Pending/Completed Filter State
  bool isPendingSelected = true;

  String? selectedProject = 'Select Project';
  String? selectedProjectPhase; // Store the phase of selected project

  List<String> regions = ['Select Region'];
  Map<String, int> regionIdMap = {};
  Map<String, List<String>> districtMap = {};
  Map<String, int> districtIdMap = {};
  Map<String, List<Map<String, dynamic>>> projectMap = {};

  List<XFile> selectedImages = [];
  List<File> inspectionNoteFiles = []; // For inspection notes
  bool isLoading = true;
  bool isLoadingDistricts = false;
  bool isLoadingProjects = false;
  String selectedDate = 'Date';
  String currentLocation = 'Getting location...';
  bool isGettingLocation = false;
  List<Map<String, dynamic>> allProjects = [];

  List<Map<String, dynamic>> recentUpdates = [];
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
  GlobalKey<RefreshIndicatorState>();

  // Store the user ID globally
  String? _userId;

  @override
  void initState() {
    super.initState();
    _initializeUserId();
  }

  // Initialize user ID before loading data
  Future<void> _initializeUserId() async {
    try {
      _userId = await TokenManager.getId();
      print("User ID initialized: $_userId");
      await _loadInitialData();
    } catch (e) {
      print("Error initializing user ID: $e");
      setState(() {
        isLoading = false;
      });
    }
  }

  // Load all initial data
  // Fix the _loadInitialData method
  Future<void> _loadInitialData() async {
    if (_userId == null) {
      print("User ID is null, skipping data load");
      setState(() {
        isLoading = false;
      });
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await Future.wait([
        _fetchProjects(),
        _fetchRecentUpdates(),
        _getCurrentLocation(),
      ], eagerError: true);
    } catch (e) {
      print('Error loading initial data: $e');
      // Show error but don't keep loading
    } finally {
      // Always set loading to false, even if there's an error
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _refreshAllData() async {
    if (_userId == null) {
      await _initializeUserId();
      return;
    }

    try {
      await Future.wait([
        _fetchProjects(), // Changed from _fetchRegions()
        _fetchRecentUpdates(),
        _getCurrentLocation(),
      ]);
    } catch (e) {
      print('Error refreshing data: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error refreshing data'),
          backgroundColor: Palette.error,
        ),
      );
    }
  }

  // Function to get current location
  Future<void> _getCurrentLocation() async {
    setState(() {
      isGettingLocation = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          isGettingLocation = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            isGettingLocation = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          isGettingLocation = false;
        });
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark placemark = placemarks.first;


      // Construct a more robust address string
      List<String> addressParts = [];
      if (placemark.name != null && placemark.name!.isNotEmpty) addressParts.add(placemark.name!);
      if (placemark.subLocality != null && placemark.subLocality!.isNotEmpty) addressParts.add(placemark.subLocality!);
      if (placemark.locality != null && placemark.locality!.isNotEmpty) addressParts.add(placemark.locality!);
      if (placemark.administrativeArea != null && placemark.administrativeArea!.isNotEmpty) addressParts.add(placemark.administrativeArea!);
      if (placemark.postalCode != null && placemark.postalCode!.isNotEmpty) addressParts.add(placemark.postalCode!);


      // Remove duplicates and join
      String address = addressParts.toSet().join(', ');

      if (address.isEmpty) {
        address = "Unknown Location";
      }

      // Store as Composite String: Address|Lat,Long
      String compositeLocation = '$address|${position.latitude},${position.longitude}';

      print('DEBUG: Generated composite location: $compositeLocation');

      setState(() {
        currentLocation = compositeLocation;
        isGettingLocation = false;
      });
    } catch (e) {
      print('Location error: $e');
      setState(() {
        currentLocation = 'Error getting location';
        isGettingLocation = false;
      });
    }
  }

  Future<void> _fetchProjects() async {
    if (_userId == null) {
      print("User ID is null, cannot fetch projects");
      return;
    }

    setState(() {
      isLoading = true;
    });

    var headers = {
      'accept': 'application/json',
      'X-CSRFTOKEN': 'WrtiuiGWdDacC5OceFJN0umbssx646Ah',
    };
    print("*********************************************");
    print('${BaseUrls.getProjects}?auth_id=$_userId');

    try {
      var request = http.Request(
        'GET',
        Uri.parse(
          '${BaseUrls.getProjects}?auth_id=$_userId',
        ), // You'll need to create this endpoint or use existing one
      );

      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();
      String body = await response.stream.bytesToString();

      print("Projects API Response Status Code: ${response.statusCode}");
      print("Projects API Response Body: $body");

      if (response.statusCode == 200) {
        final data = json.decode(body);
        List<Map<String, dynamic>> projects = [];

        if (data['data'] != null && data['data']['Project'] != null) {
          projects =
              (data['data']['Project'] as List).map((project) {
                return {
                  'id': project['id'],
                  'title': project['title'] ?? 'N/A',
                  'phase': project['phase'] ?? 'N/A',
                };
              }).toList();
        }

        setState(() {
          selectedProject = 'Select Project';
          selectedProjectPhase = null;
          // Store projects in a simple list instead of map
          // You'll need to add a variable: List<Map<String, dynamic>> allProjects = [];
          allProjects = projects;
        });
      }
    } catch (e) {
      print('Projects API exception: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate =
        "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  // Function to pick inspection note based on project phase
  void _addInspectionNoteImage() async {
    if (selectedProject == null || selectedProject == 'Select Project' || selectedProjectPhase == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please select a project first'), backgroundColor: Palette.error));
      return;
    }
    if (inspectionNoteFiles.length >= 1) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Maximum 1 file allowed'), backgroundColor: Palette.error));
      return;
    }

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
      );

      if (result != null) {
        final List<File> files = result.paths
            .where((path) => path != null)
            .map((path) => File(path!))
            .toList();

        final filesToAdd = files.take(1).toList();

        setState(() {
          inspectionNoteFiles.clear(); // Ensure only 1 file is kept
          inspectionNoteFiles.addAll(filesToAdd);
        });

        if (files.length > 1) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Only 1 file added. Maximum 1 file allowed.'),
            backgroundColor: Palette.warning,
          ));
        }
      }
    } catch (e) {
      print('Error picking files: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error selecting files: $e'),
        backgroundColor: Palette.error,
      ));
    }
  }

  void _showAddMoreInspectionNoteDialog() {
    if (inspectionNoteFiles.length >= 1) return;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Add More Files?', style: TextStyle(fontWeight: FontWeight.w600, color: Palette.textPrimary)),
          content: Text('You can add ${1 - inspectionNoteFiles.length} more file.', style: TextStyle(color: Palette.textSecondary)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Done', style: TextStyle(color: Palette.textSecondary)),
            ),
            TextButton(
              onPressed: () { Navigator.of(context).pop(); _addInspectionNoteImage(); },
              child: Text('Add More', style: TextStyle(color: Palette.primary, fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    );
  }

  // Function to pick images based on project phase
  void _addImage() async {
    // Check if project is selected
    if (selectedProject == null ||
        selectedProject == 'Select Project' ||
        selectedProjectPhase == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a project first'),
          backgroundColor: Palette.error,
        ),
      );
      return;
    }

    // Check if already at limit
    if (selectedImages.length >= 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Maximum 6 photos allowed'),
          backgroundColor: Palette.error,
        ),
      );
      return;
    }

    final ImagePicker picker = ImagePicker();
    final remainingSlots = 6 - selectedImages.length;

    try {
      if (selectedProjectPhase == 'ONGOING') {
        // Show dialog choice
        await _showImageSourceDialog();
      } else if (selectedProjectPhase == 'COMPLETED') {
        final List<XFile>? pickedFiles = await picker.pickMultiImage(
          maxWidth: 1920,
          maxHeight: 1080,
          imageQuality: 80,
        );

        if (pickedFiles != null && pickedFiles.isNotEmpty) {
          final filesToAdd = pickedFiles.take(remainingSlots).toList();
          setState(() {
            selectedImages.addAll(filesToAdd);
          });

          if (pickedFiles.length > remainingSlots) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Only ${remainingSlots} photo(s) added. Maximum 6 photos allowed.',
                ),
                backgroundColor: Palette.warning,
              ),
            );
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to determine project phase'),
            backgroundColor: Palette.error,
          ),
        );
      }
    } catch (e) {
      print('Error picking images: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting images: $e'),
          backgroundColor: Palette.error,
        ),
      );
    }
  }

  Future<void> _showImageSourceDialog() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Palette.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Wrap(
          children: <Widget>[
            ListTile(
              leading: Icon(Icons.photo_library, color: Palette.primary),
              title: Text('Gallery', style: TextStyle(color: Palette.textPrimary)),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: Icon(Icons.photo_camera, color: Palette.primary),
              title: Text('Camera', style: TextStyle(color: Palette.textPrimary)),
              onTap: () {
                Navigator.of(context).pop();
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    try {
      if (source == ImageSource.gallery) {
        // Using pickMultiImage for gallery to be more convenient
        final List<XFile>? pickedFiles = await picker.pickMultiImage(
          maxWidth: 1920,
          maxHeight: 1080,
          imageQuality: 80,
        );

        if (pickedFiles != null && pickedFiles.isNotEmpty) {
          final remainingSlots = 6 - selectedImages.length;
          final filesToAdd = pickedFiles.take(remainingSlots).toList();

          setState(() {
            selectedImages.addAll(filesToAdd);
          });

          if (pickedFiles.length > remainingSlots) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Only ${remainingSlots} photo(s) added. Maximum 6 photos allowed.',
                ),
                backgroundColor: Palette.warning,
              ),
            );
          }
        }
      } else {
        // Camera
        final XFile? pickedFile = await picker.pickImage(
          source: source,
          maxWidth: 1920,
          maxHeight: 1080,
          imageQuality: 80,
        );

        if (pickedFile != null) {
          setState(() {
            selectedImages.add(pickedFile);
          });

          // If there are remaining slots, ask if user wants to add more
          if (selectedImages.length < 6) {
            _showAddMoreDialog();
          }
        }
      }
    } catch (e) {
      print('Error picking image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting image: $e'),
          backgroundColor: Palette.error,
        ),
      );
    }
  }

  // Show dialog to add more photos (for ONGOING projects)
  void _showAddMoreDialog() {
    if (selectedImages.length >= 6) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Add More Photos?',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Palette.textPrimary,
            ),
          ),
          content: Text(
            'You can add ${6 - selectedImages.length} more photo(s).',
            style: TextStyle(color: Palette.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Done',
                style: TextStyle(color: Palette.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _addImage(); // Recursively call to add more
              },
              child: Text(
                'Add More',
                style: TextStyle(
                  color: Palette.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Function to submit the form with POST API
  Future<void> _submitUpdate() async {
    // Check if user ID is available
    if (_userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('User not authenticated. Please login again.'),
          backgroundColor: Palette.error,
        ),
      );
      await _initializeUserId();
      return;
    }

    // Check if images are selected
    if (selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select at least one image'),
          backgroundColor: Palette.error,
        ),
      );
      return;
    }

    // Check if date is selected
    // Check if date is selected (Only for Pending)
    if (isPendingSelected && selectedDate == 'Date') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a date'),
          backgroundColor: Palette.error,
        ),
      );
      return;
    }

    // Check if location is obtained
    if (currentLocation.isEmpty ||
        currentLocation == 'Getting location...' ||
        currentLocation.contains('Error')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please wait for location to be fetched'),
          backgroundColor: Palette.error,
        ),
      );
      return;
    }

    // Check if project is selected
    if (selectedProject == null ||
        selectedProject!.isEmpty ||
        selectedProject == 'All Projects') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a project'),
          backgroundColor: Palette.error,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Check location permission first
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _requestLocationPermission(context);
        setState(() {
          isLoading = false;
        });
        return;
      }

      // Get user ID
      final fetchedUserId = await TokenManager.getId();

      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${BaseUrls.addSiteVisit}'),
      );

      // Add headers if required
      request.headers.addAll({
        'accept': 'application/json',
        'X-CSRFTOKEN': 'WrtiuiGWdDacC5OceFJN0umbssx646Ah',
      });

      // Add fields
      final String finalDate = isPendingSelected ? selectedDate : DateTime.now().toString().split(' ')[0];
      final String finalNotes = isPendingSelected ? _descriptionController.text.trim() : 'Completed Site Visit Update';

      request.fields.addAll({
        'visit_date': finalDate,
        'notes': finalNotes,
        'location': currentLocation,
        'created_by': fetchedUserId.toString(),
        'project': selectedProject.toString(),
        'visited_by': fetchedUserId.toString(),
      });

      // Debug prints
      print("--------- REQUEST DEBUG ---------");
      print("Request URL: ${request.url}");
      print("Request Fields: ${jsonEncode(request.fields)}");

      // Add inspection note (Strictly ONE file)
      if (inspectionNoteFiles.isNotEmpty) {
        print("Adding inspection note: ${inspectionNoteFiles.first.path}");
        var noteFile = await http.MultipartFile.fromPath(
          'inspection_note',
          inspectionNoteFiles.first.path,
        );
        request.files.add(noteFile);
      }

      // Add images
      for (int i = 0; i < selectedImages.length; i++) {
        print("Adding image: ${selectedImages[i].path}");
        var imageFile = await http.MultipartFile.fromPath(
          'photos',
          selectedImages[i].path,
        );
        request.files.add(imageFile);
      }
      print("---------------------------------");

      // Send request
      final streamedResponse = await request.send();

      // Read response
      final responseBody = await streamedResponse.stream.bytesToString();

      print("--------- RESPONSE DEBUG ---------");
      print("Status Code: ${streamedResponse.statusCode}");
      print("Response Body: $responseBody");
      print("----------------------------------");

      // Handle response
      if (streamedResponse.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Site visit added successfully!'),
            backgroundColor: Palette.success,
          ),
        );

        // Clear form
        _descriptionController.clear();
        setState(() {
          selectedImages.clear();
          inspectionNoteFiles.clear();
          selectedDate = 'Date';
        });

        Navigator.pushNamedAndRemoveUntil(
          context,
          '/dashboard',
              (route) => false,
          arguments: true, // Pass refresh flag as argument
        );

        // Immediately refresh all data
        await _refreshAllData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to add site visit: ${streamedResponse.statusCode}',
            ),
            backgroundColor: Palette.error,
          ),
        );
      }
    } catch (e) {
      print('API Exception: $e');
      String errorMessage = 'Error: $e';

      // Handle Network/Socket exceptions properly
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Network is unreachable') ||
          e.toString().contains('ClientException')) {
        errorMessage = 'Network error. Please check your internet connection.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Palette.error,
        ),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _requestLocationPermission(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          // Permission denied, you can show a dialog or snackbar if needed
          print('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Permission permanently denied, you can show a dialog or snackbar if needed
        print('Location permission permanently denied');
      }

      // If permission is granted, get the current location
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        try {
          Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
          );
          print(
            'Location obtained: ${position.latitude}, ${position.longitude}',
          );
        } catch (e) {
          print('Error getting location: $e');
        }
      }
    });
  }

  // Add this method to debug the photo data structure
  void _debugPhotoStructure() {
    if (recentUpdates.isNotEmpty) {
      print('=== DEBUG: Photo Structure Analysis ===');
      for (int i = 0; i < recentUpdates.length; i++) {
        final update = recentUpdates[i];
        final photos = update['photos'];
        print('Update $i photos type: ${photos.runtimeType}');
        print('Update $i photos: $photos');

        if (photos is List && photos.isNotEmpty) {
          for (int j = 0; j < photos.length; j++) {
            final photo = photos[j];
            print('  Photo $j type: ${photo.runtimeType}');
            print('  Photo $j: $photo');
          }
        }
        print('---');
      }
      print('=== END DEBUG ===');
    }
  }

  Future<void> _fetchRecentUpdates() async {
    if (_userId == null) {
      print("User ID is null, cannot fetch recent updates");
      return;
    }

    try {
      print("Fetching updates with User ID: $_userId");

      var headers = {
        'accept': 'application/json',
        'X-CSRFTOKEN': 'WrtiuiGWdDacC5OceFJN0umbssx646Ah',
      };

      // ADD auth_id to the URL
      var request = http.Request(
        'GET',
        Uri.parse(
          '${BaseUrls.getSiteVisitByVisitId}?visited_by_id=$_userId&auth_id=$_userId',
        ),
      );

      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();
      String responseBody = await response.stream.bytesToString();

      print("--------- GET SITE VISITS DEBUG ---------");
      print("Status Code: ${response.statusCode}");
      print("Request URL with auth_id: ${request.url}");
      print("Response Body: $responseBody");
      print("----------------------------------------");

      if (response.statusCode == 200) {
        final data = json.decode(responseBody);

        if (data['data'] != null && data['data']['SiteVisit'] != null) {
          List<Map<String, dynamic>> apiUpdates =
          (data['data']['SiteVisit'] as List).map((item) {
            return {
              'id': item['id'] ?? 'N/A',
              'visit_date': item['visit_date'] ?? 'N/A',
              'notes': item['notes'] ?? 'N/A',
              'location': item['location'] ?? 'N/A',
              'project': item['project'] ?? {},
              'photos': item['photos'] ?? [],
              'created_by': item['created_by'] ?? {},
              'created_at': item['created_at'] ?? '',
            };
          }).toList();

          apiUpdates.sort((a, b) {
            String dateA = a['visit_date']?.toString() ?? '';
            String dateB = b['visit_date']?.toString() ?? '';
            return dateB.compareTo(dateA);
          });

          setState(() {
            recentUpdates = apiUpdates;
          });

          // Debug the photo structure
          _debugPhotoStructure();
          print("Parsed ${recentUpdates.length} updates successfully");
        }
      }
    } catch (e) {
      print('Exception fetching site visits: $e');
      setState(() {
        recentUpdates = [];
      });
    }
  }

  // Helper to get counts
  int _getOngoingCount() {
    int count = 0;
    for (var update in recentUpdates) {
      final project = update['project'];
      String phase = 'N/A';

      if (project != null && project['id'] != null) {
        final fullProject = allProjects.firstWhere(
              (p) => p['id'].toString() == project['id'].toString(),
          orElse: () => {},
        );
        if (fullProject.isNotEmpty) {
          phase = fullProject['phase']?.toString().toUpperCase() ?? 'N/A';
        } else {
          phase = project['phase']?.toString().toUpperCase() ?? 'N/A';
        }
      }

      if (phase == 'ONGOING') {
        count++;
      }
    }
    return count;
  }

  int _getCompletedCount() {
    int count = 0;
    for (var update in recentUpdates) {
      final project = update['project'];
      String phase = 'N/A';

      if (project != null && project['id'] != null) {
        final fullProject = allProjects.firstWhere(
              (p) => p['id'].toString() == project['id'].toString(),
          orElse: () => {},
        );
        if (fullProject.isNotEmpty) {
          phase = fullProject['phase']?.toString().toUpperCase() ?? 'N/A';
        } else {
          phase = project['phase']?.toString().toUpperCase() ?? 'N/A';
        }
      }

      if (phase == 'COMPLETED') {
        count++;
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: Palette.scaffoldBackground,
        appBar: AppBar(
          title: Text(
            'Add Site Visits',
            style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.5),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          foregroundColor: Palette.textLight,
          elevation: 0,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Palette.primaryDark, Palette.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          actions: [
            Container(
              margin: EdgeInsets.only(right: 12),
              child: Icon(
                Icons.location_on,
                color: Palette.textLight.withOpacity(0.9),
              ),
            ),
          ],
        ),
        body:
        isLoading
            ? Center(
          child: CircularProgressIndicator(color: Palette.primary),
        )
            : RefreshIndicator(
          key: _refreshIndicatorKey,
          onRefresh: _refreshAllData,
          color: Palette.primary,
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Form Container
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Palette.cardBackground,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: Palette.elevatedShadow,
                    border: Border.all(
                      color: Palette.primary.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Form Header
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Palette.primary.withOpacity(0.15),
                                  Palette.accent.withOpacity(0.1),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.edit_location_alt,
                              color: Palette.primary,
                              size: 24,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Site Visit Details',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Palette.textPrimary,
                                  ),
                                ),
                                Text(
                                  'Fill in the information below',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Palette.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),
                      Divider(color: Palette.divider, height: 1),
                      SizedBox(height: 20),



                      // Toggle Switch for Pending/Completed
                      ToggleSwitchWidget(
                        isPendingSelected: isPendingSelected,
                        onToggle: (value) {
                          setState(() {
                            isPendingSelected = value;
                          });
                        },
                        onResetSelection: () {
                          setState(() {
                            selectedProject = 'Select Project';
                            selectedProjectPhase = null;
                            selectedImages.clear();
                            inspectionNoteFiles.clear();
                          });
                        },
                      ),
                      SizedBox(height: 20),

                      // Remove all region and district related UI sections

                      // Keep only this project selection section:
                      SectionLabel(
                        label: 'Select Project',
                        icon: Icons.work_outline,
                        isRequired: true,
                      ),
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Palette.scaffoldBackground,
                          border: Border.all(
                            color: Palette.border,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String?>(
                            value: selectedProject,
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
                            onChanged: (newValue) {
                              setState(() {
                                selectedProject = newValue;
                                // Find and store the phase of selected project
                                if (newValue != null &&
                                    newValue != 'Select Project') {
                                  final project = allProjects
                                      .firstWhere(
                                        (p) =>
                                    p['id'].toString() ==
                                        newValue,
                                    orElse: () => {'phase': 'N/A'},
                                  );
                                  selectedProjectPhase =
                                      project['phase']
                                          ?.toString()
                                          .toUpperCase();
                                  // Clear images when project changes
                                  selectedImages.clear();
                                  inspectionNoteFiles.clear();
                                } else {
                                  selectedProjectPhase = null;
                                  selectedImages.clear();
                                  inspectionNoteFiles.clear();
                                }
                              });
                            },
                            items: [
                              DropdownMenuItem<String?>(
                                value: 'Select Project',
                                child: Text(
                                  'Select Project',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color:
                                    selectedProject ==
                                        'Select Project'
                                        ? Palette.textSecondary
                                        .withOpacity(0.7)
                                        : Palette.textSecondary,
                                    fontWeight: FontWeight.w500,
                                    fontStyle:
                                    selectedProject ==
                                        'Select Project'
                                        ? FontStyle.italic
                                        : FontStyle.normal,
                                  ),
                                ),
                              ),
                              ...allProjects
                                  .where((project) {
                                final phase = project['phase']?.toString().toUpperCase() ?? 'N/A';
                                if (isPendingSelected) {
                                  return phase == 'ONGOING';
                                } else {
                                  return phase == 'COMPLETED';
                                }
                              })
                                  .map<
                                  DropdownMenuItem<String?>
                              >((project) {
                                return DropdownMenuItem<String?>(
                                  value: project['id'].toString(),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 6,
                                    ),
                                    child: Text(
                                      project['title'],
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Palette.textSecondary,
                                        fontWeight: FontWeight.w500,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 16),

                      SizedBox(height: 16),

                      // Date Selection (Only for Pending)
                      if (isPendingSelected) ...[
                        SectionLabel(
                          label: 'Visit Date',
                          icon: Icons.calendar_month_outlined,
                          isRequired: true,
                        ),
                        GestureDetector(
                          onTap: () => _selectDate(context),
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Palette.scaffoldBackground,
                              border: Border.all(
                                color: Palette.border,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Palette.primary.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      8,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.calendar_today_rounded,
                                    color: Palette.primary,
                                    size: 18,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    selectedDate == 'Date'
                                        ? 'Select visit date'
                                        : selectedDate,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color:
                                      selectedDate == 'Date'
                                          ? Palette.textMuted
                                          : Palette.textPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: Palette.textMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                      ],

                      // Notes (Only for Pending)
                      if (isPendingSelected) ...[
                        SectionLabel(
                          label: 'Notes',
                          icon: Icons.notes_outlined,
                          isRequired: false,
                        ),
                        TextField(
                          controller: _descriptionController,
                          maxLines: 4,
                          style: TextStyle(
                            fontSize: 15,
                            color: Palette.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText:
                            'Enter detailed description of the site...',
                            hintStyle: TextStyle(
                              color: Palette.textMuted,
                              fontSize: 15,
                            ),
                            filled: true,
                            fillColor: Palette.scaffoldBackground,
                            contentPadding: EdgeInsets.all(16),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Palette.border,
                                width: 1.5,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Palette.border,
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Palette.primary,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 20),

                        // Inspection Note Section
                        SectionLabel(
                          label: 'Inspection Note',
                          icon: Icons.note_add_outlined,
                          isRequired: false,
                        ),
                        GestureDetector(
                          onTap: _addInspectionNoteImage,
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Palette.primary.withOpacity(0.08),
                                  Palette.accent.withOpacity(0.05),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(
                                color: Palette.primary.withOpacity(0.3),
                                width: 2,
                                style: BorderStyle.solid,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Palette.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: Icon(
                                    Icons.attach_file_rounded,
                                    size: 28,
                                    color: Palette.primary,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Tap to add inspection note files',
                                  style: TextStyle(
                                    color: Palette.primary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Select a file (PDF, DOC, DOCX) ',
                                  style: TextStyle(
                                    color: Palette.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                                if (inspectionNoteFiles.isNotEmpty) ...[
                                  SizedBox(height: 4),
                                  Text(
                                    '${inspectionNoteFiles.length}/1 file selected',
                                    style: TextStyle(
                                      color: Palette.primary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (inspectionNoteFiles.isNotEmpty) ...[
                          SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: inspectionNoteFiles.asMap().entries.map((entry) {
                              final index = entry.key;
                              final file = entry.value;
                              final isImage = file.path.toLowerCase().endsWith('.jpg') ||
                                  file.path.toLowerCase().endsWith('.jpeg') ||
                                  file.path.toLowerCase().endsWith('.png');

                              return Stack(
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Palette.border),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: isImage ? FutureBuilder<Uint8List>(
                                        future: file.readAsBytes(),
                                        builder: (context, snapshot) {
                                          if (snapshot.hasData && snapshot.data != null) {
                                            return Image.memory(
                                              snapshot.data!,
                                              width: 80,
                                              height: 80,
                                              fit: BoxFit.cover,
                                            );
                                          } else {
                                            return Container(
                                              color: Palette.scaffoldBackground,
                                              child: Icon(Icons.image, size: 40, color: Palette.textMuted),
                                            );
                                          }
                                        },
                                      ) : Container(
                                        color: Palette.scaffoldBackground,
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                                file.path.toLowerCase().endsWith('.pdf') ? Icons.picture_as_pdf : Icons.insert_drive_file,
                                                size: 30,
                                                color: Palette.primary
                                            ),
                                            SizedBox(height: 4),
                                            Padding(
                                              padding: EdgeInsets.symmetric(horizontal: 4),
                                              child: Text(
                                                file.path.split('/').last,
                                                style: TextStyle(fontSize: 10, color: Palette.textSecondary),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: -8,
                                    right: -8,
                                    child: IconButton(
                                      icon: Icon(Icons.remove_circle, color: Palette.error),
                                      onPressed: () {
                                        setState(() {
                                          inspectionNoteFiles.removeAt(index);
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ],
                        SizedBox(height: 20),
                      ],
                      SizedBox(height: 20),

                      // Images Section
                      SectionLabel(
                        label: 'Site Photos',
                        icon: Icons.photo_library_outlined,
                        isRequired: false,
                      ),
                      GestureDetector(
                        onTap: _addImage,
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Palette.primary.withOpacity(0.08),
                                Palette.accent.withOpacity(0.05),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(
                              color: Palette.primary.withOpacity(0.3),
                              width: 2,
                              style: BorderStyle.solid,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Palette.primary.withOpacity(
                                    0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    50,
                                  ),
                                ),
                                child: Icon(
                                  selectedProjectPhase == 'ONGOING'
                                      ? Icons.camera_alt_rounded
                                      : selectedProjectPhase ==
                                      'COMPLETED'
                                      ? Icons.photo_library_rounded
                                      : Icons.add_a_photo_rounded,
                                  size: 28,
                                  color: Palette.primary,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                selectedProjectPhase == 'ONGOING'
                                    ? 'Tap to take photos'
                                    : selectedProjectPhase ==
                                    'COMPLETED'
                                    ? 'Tap to select photos'
                                    : 'Tap to add photos',
                                style: TextStyle(
                                  color: Palette.primary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                selectedProjectPhase == 'ONGOING'
                                    ? 'Take photos using camera (Max 6)'
                                    : selectedProjectPhase ==
                                    'COMPLETED'
                                    ? 'Select images from gallery (Max 6)'
                                    : 'Select a project first',
                                style: TextStyle(
                                  color: Palette.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                              if (selectedImages.isNotEmpty) ...[
                                SizedBox(height: 4),
                                Text(
                                  '${selectedImages.length}/6 photos selected',
                                  style: TextStyle(
                                    color: Palette.primary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      if (selectedImages.isNotEmpty) ...[
                        SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children:
                          selectedImages.asMap().entries.map((
                              entry,
                              ) {
                            final index = entry.key;
                            final image = entry.value;
                            return Stack(
                              children: [
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    borderRadius:
                                    BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Palette.border,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius:
                                    BorderRadius.circular(8),
                                    child: FutureBuilder<Uint8List>(
                                      future: image.readAsBytes(),
                                      builder: (context, snapshot) {
                                        if (snapshot.hasData &&
                                            snapshot.data != null) {
                                          return Image.memory(
                                            snapshot.data!,
                                            width: 80,
                                            height: 80,
                                            fit: BoxFit.cover,
                                          );
                                        } else {
                                          return Container(
                                            color:
                                            Palette
                                                .scaffoldBackground,
                                            child: Icon(
                                              Icons.image,
                                              size: 40,
                                              color:
                                              Palette.textMuted,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: -8,
                                  right: -8,
                                  child: IconButton(
                                    icon: Icon(
                                      Icons.remove_circle,
                                      color: Palette.error,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        selectedImages.removeAt(
                                          index,
                                        );
                                      });
                                    },
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 24),

                // Submit Button
                Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors:
                      isLoading
                          ? [Palette.textMuted, Palette.textMuted]
                          : [Palette.primary, Palette.primaryLight],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow:
                    isLoading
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
                      onTap:
                      isLoading
                          ? null
                          : () async {
                        if (_userId == null) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(
                            SnackBar(
                              content: Text(
                                'User not authenticated',
                              ),
                              backgroundColor: Palette.error,
                            ),
                          );
                          return;
                        }

                        LocationPermission permission =
                        await Geolocator.checkPermission();
                        if (permission ==
                            LocationPermission.denied ||
                            permission ==
                                LocationPermission
                                    .deniedForever) {
                          _requestLocationPermission(context);
                        } else {
                          await _submitUpdate();
                        }
                      },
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
                ),

                SizedBox(height: 28),

                // Recent Updates Section Header
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Palette.primary.withOpacity(0.15),
                              Palette.accent.withOpacity(0.08),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.history_rounded,
                          color: Palette.primary,
                          size: 22,
                        ),
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isPendingSelected ? 'Recent Site Visits' : 'Completed Projects',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Palette.textPrimary,
                            ),
                          ),
                          if (isPendingSelected)
                            Text(
                              '${_getOngoingCount()} visits recorded',
                              style: TextStyle(
                                fontSize: 13,
                                color: Palette.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),

                RecentUpdatesList(
                  recentUpdates: recentUpdates,
                  allProjects: allProjects,
                  isPendingSelected: isPendingSelected,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}