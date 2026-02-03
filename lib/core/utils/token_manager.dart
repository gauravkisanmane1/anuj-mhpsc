import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenManager {
  // 🔹 Keys for storage
  static const String _idKey = 'id';
  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';
  static const String _designationKey = 'designation';
  static const String _userTypeKey = 'user_type';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _showOnboardingKey = 'show_onboarding';

  // User type constants
  static const String userTypeRegional = 'REGIONAL';

  // =========================================================
  // 🔹 CLEAR TOKENS
  // =========================================================

  static Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_idKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_designationKey);
    await prefs.remove(_userTypeKey);
    await prefs.remove(_isLoggedInKey);
    await prefs.remove(_showOnboardingKey);
  }

  // =========================================================
  // 🔹 CLEAR *ALL* PREFS
  // =========================================================
  static Future<void> clearAllPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); // Wipes every key–value pair in SharedPreferences
    debugPrint("🗑️ All SharedPreferences cleared");
  }

  // =========================================================
  // 🔹 GENERIC SAVE / GET FUNCTIONS
  // =========================================================

  static Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  static Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  static Future<void> saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  static Future<bool?> getBool(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }

  static Future<void> delete(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  // =========================================================
  // 🔹 USER DATA FUNCTIONS
  // =========================================================

  // 🔹 Save ID (primary key)
  static Future<void> saveId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_idKey, id);
  }

  // 🔹 Get ID (primary key)
  static Future<String?> getId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_idKey);
  }

  // 🔹 Save User ID (username/login id)
  static Future<void> saveUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
  }

  // 🔹 Get User ID (username/login id)
  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  // 🔹 Save Username (full name)
  static Future<void> saveUserName(String userName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, userName);
  }

  // 🔹 Get Username (full name)
  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  // 🔹 Save Designation
  static Future<void> saveDesignation(String designation) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_designationKey, designation);
  }

  // 🔹 Get Designation
  static Future<String?> getDesignation() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_designationKey);
  }

  // 🔹 Save User Type
  static Future<void> saveUserType(String userType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userTypeKey, userType.toUpperCase());
  }

  // 🔹 Get User Type
  static Future<String?> getUserType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userTypeKey);
  }

  // 🔹 Check if user is REGIONAL
  static Future<bool> isRegionalUser() async {
    final userType = await getUserType();
    return userType?.toUpperCase() == userTypeRegional;
  }

  // 🔹 Save Login Status
  static Future<void> saveLoginStatus(bool isLoggedIn) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, isLoggedIn);
  }

  // 🔹 Get Login Status
  static Future<bool> getLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  // 🔹 Save User Profile Data (all at once)
  static Future<void> saveUserProfile({
    required String id,
    required String userId,
    required String userName,
    required String designation,
    required String userType,
    String? mobileNumber,
    String? email,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_idKey, id);
    await prefs.setString(_userIdKey, userId);
    await prefs.setString(_userNameKey, userName);
    await prefs.setString(_designationKey, designation);
    await prefs.setString(_userTypeKey, userType.toUpperCase());
    await prefs.setBool(_isLoggedInKey, true); // Set login status to true

    if (mobileNumber != null) {
      await prefs.setString('mobile_number', mobileNumber);
    }

    if (email != null) {
      await prefs.setString('email', email);
    }
  }

  static Future<void> saveSelectedProjectId(String projectId) async {
    await saveString('selected_project_id', projectId);
  }

  static Future<String?> getSelectedProjectId() async {
    return await getString('selected_project_id');
  }

  // =========================================================
  // 🔹 APP PREFERENCES
  // =========================================================

  static Future<bool> getShowOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_showOnboardingKey) ?? true;
    } catch (e) {
      debugPrint('Error reading onboarding flag: $e');
      return true;
    }
  }

  static Future<void> setShowOnboarding(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_showOnboardingKey, value);
    } catch (e) {
      debugPrint('Error saving onboarding flag: $e');
    }
  }

  // =========================================================
  // 🔹 LOGIN STATUS - Updated version
  // =========================================================

  static Future<bool> isLoggedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getString(_idKey);
      final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;

      // User is logged in if we have an ID AND login status is true
      return id != null && id.isNotEmpty && isLoggedIn;
    } catch (e) {
      debugPrint('Error checking login status: $e');
      return false;
    }
  }

  // 🔹 Get User Profile Summary
  static Future<Map<String, String?>> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      'id': prefs.getString(_idKey),
      'user_id': prefs.getString(_userIdKey),
      'user_name': prefs.getString(_userNameKey),
      'designation': prefs.getString(_designationKey),
      'user_type': prefs.getString(_userTypeKey),
      'mobile_number': prefs.getString('mobile_number'),
      'email': prefs.getString('email'),
    };
  }
}