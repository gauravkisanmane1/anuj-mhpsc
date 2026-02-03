import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mhpsc/core/utils/urls.dart';
import 'package:mhpsc/core/utils/token_manager.dart';
import '../models/user_model.dart';

class AuthService {
  Future<Map<String, dynamic>> login(String userId, String password) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('${BaseUrls.login}'));

      request.fields.addAll({
        'user_id': userId,
        'password': password,
        'platform': 'app',
      });

      http.StreamedResponse response = await request.send();
      final responseString = await response.stream.bytesToString();
      final responseData = json.decode(responseString);

      if (responseData['success'] == true) {
        if (responseData['data'] != null) {
          final responseDataMap = responseData['data'];

          if (responseDataMap['user'] == null) {
            return {
              'success': false,
              'message': 'Invalid user data received. Please contact support.'
            };
          }

          final userData = responseDataMap['user'];
          if (userData['id'] == null) {
            return {
              'success': false,
              'message': 'Invalid user data received. Please contact support.'
            };
          }

          // Create User Model
          final user = UserModel.fromJson(userData);

          // Save Data
          await TokenManager.saveUserProfile(
            id: user.id,
            userId: user.userId.isNotEmpty ? user.userId : userId,
            userName: user.name,
            designation: user.designation,
            userType: user.userType,
            mobileNumber: user.mobileNumber,
            email: user.email,
          );

          if (responseDataMap['tokens'] != null) {
            final tokens = responseDataMap['tokens'];
            if (tokens['access'] != null) {
              await TokenManager.saveString('access_token', tokens['access'].toString());
            }
            if (tokens['refresh'] != null) {
              await TokenManager.saveString('refresh_token', tokens['refresh'].toString());
            }
          }

          if (user.role != null) {
            await TokenManager.saveString('role', user.role!);
          }
          if (user.department != null) {
            await TokenManager.saveString('department', user.department!);
          }

          await TokenManager.saveString('platform', 'app');

          return {
            'success': true,
            'user': user,
            'message': 'Login successful! Welcome back, ${user.name}.'
          };
        } else {
          return {
            'success': false,
            'message': responseData['message'] ?? 'Login successful but no user data received.'
          };
        }
      } else {
        return {
          'success': false,
          'message': _getErrorMessage(response.statusCode, responseData)
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error. Please check your internet connection.'
      };
    }
  }

  String _getErrorMessage(int statusCode, dynamic responseData) {
    if (statusCode == 401) {
      return responseData['message'] ?? 'Invalid User ID or Password. Please try again.';
    } else if (statusCode == 400) {
      return responseData['message'] ?? 'Bad request. Please check your input.';
    } else if (statusCode == 403) {
      return responseData['message'] ?? 'Access denied for mobile app. Please contact administrator.';
    } else if (statusCode == 404) {
      return 'User not found. Please check your User ID.';
    } else if (statusCode == 422) {
      return responseData['message'] ?? 'Validation error. Please check your input.';
    } else if (statusCode >= 500) {
      return 'Server error. Please try again later.';
    } else {
      return responseData['message'] ?? 'Login failed with status $statusCode. Please try again.';
    }
  }
}
