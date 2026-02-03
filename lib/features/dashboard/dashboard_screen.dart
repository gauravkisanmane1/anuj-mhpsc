import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mhpsc/core/theme/app_palette.dart';
import 'package:mhpsc/core/utils/urls.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../core/utils/fetch_version.dart';
import '../../core/utils/token_manager.dart';
import '../../core/utils/update_checker.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  String _userName = 'User';
  bool _isLoading = true;
  String _currentAppVersion = '';
  String _latestAppVersion = '';
  Map<String, dynamic>? versionData;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _loadUserData();
    _requestLocationPermission();
    _checkAppVersion();
    _loadVersionData();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }



  Future<void> _loadVersionData() async {
    try {
      final data = await fetchAppVersion();

      if (data != null && context.mounted) {
        versionData = data;
        UpdateChecker.checkForUpdate(
          context,
          data['version']?.toString() ?? '0.0.0',
          data['build_number']?.toString() ?? '0',
        );
        print("API version---");
        print(data['version']);
        print(data['build_number']);
        print("---------------------");
      }
    } catch (e) {
      debugPrint('Version check failed: $e');
    }
  }

  Future<void> _loadUserData() async {
    try {
      final String? userName = await TokenManager.getUserName();
      if (userName != null && userName.isNotEmpty) {
        setState(() {
          _userName = userName;
        });
      }
    } catch (e) {
      print('Error loading user data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }



  void _requestLocationPermission() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('Location permission permanently denied');
      }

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

  Future<void> _checkAppVersion() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _currentAppVersion = packageInfo.version;
      });

      await _getLatestAppVersion();

      if (_isVersionGreater(_latestAppVersion, _currentAppVersion)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showUpdateDialog();
        });
      }
    } catch (e) {
      print('Error checking app version: $e');
    }
  }

  Future<void> _getLatestAppVersion() async {
    try {
      var headers = {
        'accept': 'application/json',
        'X-CSRFTOKEN': 'WrtiuiGWdDacC5OceFJN0umbssx646Ah',
      };

      var request = http.Request('GET', Uri.parse('${BaseUrls.getAppVersion}'));
      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        String responseBody = await response.stream.bytesToString();
        var data = jsonDecode(responseBody);

        if (data['version'] != null) {
          setState(() {
            _latestAppVersion = data['version'].toString();
          });
        }
      } else {
        print('API Error: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Error fetching latest app version: $e');
    }
  }

  bool _isVersionGreater(String version1, String version2) {
    try {
      List<String> v1Parts = version1.split('.').map((e) => e.trim()).toList();
      List<String> v2Parts = version2.split('.').map((e) => e.trim()).toList();

      for (int i = 0; i < v1Parts.length; i++) {
        int v1 = int.tryParse(v1Parts[i]) ?? 0;
        int v2 = i < v2Parts.length ? int.tryParse(v2Parts[i]) ?? 0 : 0;

        if (v1 > v2) return true;
        if (v1 < v2) return false;
      }
      return false;
    } catch (e) {
      print('Error comparing versions: $e');
      return false;
    }
  }

  void _showUpdateDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.system_update, color: Palette.primary),
              const SizedBox(width: 12),
              const Text('Update Available'),
            ],
          ),
          content: Text(
            'A new version ($_latestAppVersion) of the app is available. '
                'Please update to the latest version for the best experience.',
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Palette.primary,
                foregroundColor: Palette.textLight,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                _redirectToAppStore();
              },
              child: const Text('Update Now'),
            ),
          ],
        );
      },
    );
  }

  void _redirectToAppStore() {
    print('Redirect to app store - Latest version: $_latestAppVersion');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: Palette.scaffoldBackground,
        body:
        _isLoading
            ? Center(
          child: CircularProgressIndicator(
            color: Palette.primary,
            strokeWidth: 3,
          ),
        )
            : FadeTransition(
          opacity: _fadeAnimation,
          child: CustomScrollView(
            slivers: [
              // Custom App Bar with gradient
              SliverAppBar(
                expandedHeight: 180,
                floating: false,
                pinned: true,
                backgroundColor: Palette.primary,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: Palette.primaryGradient,
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          20,
                          16,
                          20,
                          20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Palette.whiteColor.withOpacity(
                                      0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      16,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.person_outline,
                                    color: Palette.whiteColor,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Welcome Back!',
                                        style: TextStyle(
                                          color: Palette.whiteColor
                                              .withOpacity(0.9),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _userName,
                                        style: const TextStyle(
                                          color: Palette.whiteColor,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Palette.whiteColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.logout, size: 20),
                    ),
                    color: Palette.whiteColor,
                    onPressed: () => _showLogoutConfirmation(context),
                    tooltip: 'Logout',
                  ),
                  const SizedBox(width: 8),
                ],
              ),

              // Body Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      // Quick Actions Section
                      _buildSectionHeader(
                        title: 'Quick Actions',
                        icon: Icons.flash_on_rounded,
                      ),
                      const SizedBox(height: 16),

                      // Quick Action Cards
                      Row(
                        children: [
                          Expanded(
                            child: _buildQuickActionCard(
                              title: 'Projects',
                              subtitle: 'View all sites',
                              icon: Icons.location_city_rounded,
                              color: Palette.sitesColor,
                              onTap:
                                  () => Navigator.pushNamed(
                                context,
                                '/site-info',
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildQuickActionCard(
                              title: 'Site Visits',
                              subtitle: 'Track visits',
                              icon: Icons.assignment_turned_in_rounded,
                              color: Palette.siteVisitsColor,
                              onTap:
                                  () => Navigator.pushNamed(
                                context,
                                '/site-updates',
                              ),
                            ),
                          ),
                        ],
                      ),


                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  // Add this method to your widget class:
  void _showLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // Allows tapping outside to dismiss
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(
                Icons.logout,
                color: Palette.gradient1,
                size: 24,
              ),
              SizedBox(width: 12),
              Text(
                "Logout",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          content: const Text(
            "Are you sure you want to logout?",
            style: TextStyle(fontSize: 16),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text(
                "Cancel",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close the dialog first
                await _performLogout(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Palette.gradient1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text(
                "Logout",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          actionsAlignment: MainAxisAlignment.end,
        );
      },
    );
  }

// Separate method to handle logout logic
  Future<void> _performLogout(BuildContext context) async {
    // Optional: Show a loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Clear tokens and user data
      await TokenManager.clearTokens();

      // Close loading dialog
      if (context.mounted) Navigator.of(context).pop();

      // Navigate to login screen
      if (context.mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
              (route) => false, // Remove all routes from stack
        );
      }

      // Show success message (optional)
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logged out successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (context.mounted) Navigator.of(context).pop();

      // Show error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Palette.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Palette.primary, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Palette.textPrimary,
          ),
        ),
        const Spacer(),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Palette.cardBackground,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 28, color: Palette.whiteColor),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Palette.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: Palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }


}
