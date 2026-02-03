class BaseUrls {
  // static String ip = "http://13.126.88.39:9000";
   static String ip = "http://13.126.88.39:9000"; // development

 // static String ip = "http://13.126.88.39:8005"; // Productiong

  // Auth
  static String login = "$ip/api/auth/login/";

  //version
  static String getAppVersion = "$ip/api/app_version/get-latest-app-version/";

  // Regions
  static String getRegions = "$ip/api/region/get-region/";

  // District
  static String getDistrictByRegionId =
      "$ip/api/district/get-district_by_region_id/";

  // Projects
  static String getProjects = "$ip/api/project/get-project/";

  static String getProjectByDistrictId =
      "$ip/api/project/get-project_by_district_id/";

  //Site Visit
  static String getSiteVisitByVisitId =
      "$ip/api/site_visit/get-site_visit_by_visited_by_id/";

  static String getSites = "$ip/api/project/get-project_dropdown/";

  static String addSiteVisit = "$ip/api/site_visit/add-site_visit/";

  static String getRecentActivity =
      "$ip/api/notification_log/get-notification_log/";
}
