import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:mhpsc/core/utils/urls.dart';


// 1. Create a simple function to fetch and print the data
Future<Map<String, dynamic>?> fetchAppVersion() async {
  try {
    final response = await http.get(
      Uri.parse(BaseUrls.getAppVersion),
    ).timeout(const Duration(seconds: 10)); // Add timeout

    // Handle all HTTP status codes
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['data']; // Return only the data part
    } else if (response.statusCode >= 500) {
      debugPrint('Server error: ${response.statusCode}');
      return null; // Soft fail for server errors
    } else if (response.statusCode == 404) {
      debugPrint('Version endpoint not found');
      return null;
    } else {
      debugPrint('Unexpected status: ${response.statusCode}');
      return null;
    }
  } on TimeoutException {
    debugPrint('Version check timed out');
    return null;
  } on SocketException {
    debugPrint('No internet connection');
    return null;
  } on FormatException {
    debugPrint('Invalid JSON response');
    return null;
  } catch (e) {
    debugPrint('Unexpected error: $e');
    return null;
  }
}