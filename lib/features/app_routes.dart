import 'package:flutter/material.dart';
import 'package:mhpsc/features/sites/site_information/site_info_screen.dart';
import 'package:mhpsc/features/sites/site_update/site_updates_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'inspection/inspection_schedule_screen.dart';
import 'auth/login_screen.dart';


class AppRoutes {
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String siteInfo = '/site-info';
  static const String inspectionSchedule = '/inspection-schedule';
  static const String siteUpdates = '/site-updates';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      login: (context) => LoginScreen(),
      dashboard: (context) => DashboardScreen(),
      siteInfo: (context) => SiteInfoScreen(),
      inspectionSchedule: (context) => InspectionScheduleScreen(),
      siteUpdates: (context) => SiteUpdatesScreen(),
    };
  }

  static String getInitialRoute() {
    return login;
  }
}
