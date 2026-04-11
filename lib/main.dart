import 'package:flutter/material.dart';
import 'package:mhpsc/features/sites/site_information/site_info_screen.dart';
import 'package:mhpsc/features/sites/site_update/site_updates_screen.dart';
import 'package:mhpsc/features/splash/splash_screen.dart';

import 'features/dashboard/dashboard_screen.dart';
import 'features/inspection/inspection_schedule_screen.dart';
import 'features/auth/login_screen.dart';
import 'core/widgets/connectivity_listener.dart';


void main() {
  runApp(SiteEngineerApp());
}

class SiteEngineerApp extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MSPHC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue[600]!,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.blue[600],
            side: BorderSide(color: Colors.blue[600]!),
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.blue[600]!, width: 2),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      builder: (context, child) {
        return ConnectivityListener(child: child!);
      },
      // Start with splash screen
      home: SplashScreen(),
      routes: {
        '/login': (context) => LoginScreen(),
        '/dashboard': (context) => DashboardScreen(),
        '/site-info': (context) => SiteInfoScreen(),
        '/inspection-schedule': (context) => InspectionScheduleScreen(),
        '/site-updates': (context) => SiteUpdatesScreen(),
      },
    );
  }
}