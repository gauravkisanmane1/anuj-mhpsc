// services/site_update_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:mhpsc/core/utils/urls.dart';
import 'package:mhpsc/core/utils/token_manager.dart';
import '../models/site_update_models.dart';

class SiteUpdateService {
  // Fetch Projects
  Future<List<Project>> fetchProjects(String userId) async {
    var headers = {
      'accept': 'application/json',
      'X-CSRFTOKEN': 'WrtiuiGWdDacC5OceFJN0umbssx646Ah',
    };

    try {
      var request = http.Request(
        'GET',
        Uri.parse('${BaseUrls.getProjects}?auth_id=$userId'),
      );

      request.headers.addAll(headers);
      http.StreamedResponse response = await request.send();
      String body = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = json.decode(body);
        List<Project> projects = [];

        if (data['data'] != null && data['data']['Project'] != null) {
          projects = (data['data']['Project'] as List).map((project) {
            return Project.fromJson(project);
          }).toList();
        }

        return projects;
      }
      return [];
    } catch (e) {
      print('Projects API exception: $e');
      return [];
    }
  }

  // Fetch Recent Updates
  Future<List<SiteUpdate>> fetchRecentUpdates(String userId) async {
    try {
      var headers = {
        'accept': 'application/json',
        'X-CSRFTOKEN': 'WrtiuiGWdDacC5OceFJN0umbssx646Ah',
      };

      var request = http.Request(
        'GET',
        Uri.parse('${BaseUrls.getSiteVisitByVisitId}?visited_by_id=$userId&auth_id=$userId'),
      );

      request.headers.addAll(headers);
      http.StreamedResponse response = await request.send();
      String responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = json.decode(responseBody);
        List<SiteUpdate> apiUpdates = [];

        if (data['data'] != null && data['data']['SiteVisit'] != null) {
          apiUpdates = (data['data']['SiteVisit'] as List).map((item) {
            return SiteUpdate.fromJson(item);
          }).toList();

          apiUpdates.sort((a, b) {
            String dateA = a.visitDate;
            String dateB = b.visitDate;
            return dateB.compareTo(dateA);
          });
        }

        return apiUpdates;
      }
      return [];
    } catch (e) {
      print('Exception fetching site visits: $e');
      return [];
    }
  }

  Future<bool> submitUpdate({
    required String userId,
    required String visitDate,
    required String notes,
    required String location,
    required String projectId,
    required List<File> imageFiles,
    required List<File> inspectionNoteFiles,
    required bool isPendingSelected,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${BaseUrls.addSiteVisit}'),
      );

      request.headers.addAll({
        'accept': 'application/json',
        'X-CSRFTOKEN': 'WrtiuiGWdDacC5OceFJN0umbssx646Ah',
      });

      final String finalDate = isPendingSelected ? visitDate : DateTime.now().toString().split(' ')[0];
      final String finalNotes = isPendingSelected ? notes : 'Completed Site Visit Update';

      request.fields.addAll({
        'visit_date': finalDate,
        'notes': finalNotes,
        'location': location,
        'created_by': userId,
        'project': projectId,
        'visited_by': userId,
      });

      for (File imageFile in imageFiles) {
        var multipartFile = await http.MultipartFile.fromPath(
          'photos',
          imageFile.path,
        );
        request.files.add(multipartFile);
      }

      if (inspectionNoteFiles.isNotEmpty) {
        var noteFile = await http.MultipartFile.fromPath(
          'inspection_note',
          inspectionNoteFiles.first.path,
        );
        request.files.add(noteFile);
      }

      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      return streamedResponse.statusCode == 200;
    } catch (e) {
      print('API Exception: $e');
      return false;
    }
  }

  // Get Current Location
  Future<String> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return 'Location service disabled';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return 'Location permission denied';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return 'Location permission permanently denied';
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark placemark = placemarks.first;
      List<String> addressParts = [];
      if (placemark.name != null && placemark.name!.isNotEmpty) addressParts.add(placemark.name!);
      if (placemark.subLocality != null && placemark.subLocality!.isNotEmpty) addressParts.add(placemark.subLocality!);
      if (placemark.locality != null && placemark.locality!.isNotEmpty) addressParts.add(placemark.locality!);
      if (placemark.administrativeArea != null && placemark.administrativeArea!.isNotEmpty) addressParts.add(placemark.administrativeArea!);
      if (placemark.postalCode != null && placemark.postalCode!.isNotEmpty) addressParts.add(placemark.postalCode!);

      String address = addressParts.toSet().join(', ');
      if (address.isEmpty) {
        address = "Unknown Location";
      }

      return '$address|${position.latitude},${position.longitude}';
    } catch (e) {
      print('Location error: $e');
      return 'Error getting location';
    }
  }

  // Request Location Permission
  Future<void> requestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
  }
}