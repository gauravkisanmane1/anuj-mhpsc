// models/site_update_models.dart
class Project {
  final String id;
  final String title;
  final String phase;

  Project({
    required this.id,
    required this.title,
    required this.phase,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'N/A',
      phase: json['phase']?.toString() ?? 'N/A',
    );
  }
}

class SiteUpdate {
  final String id;
  final String visitDate;
  final String notes;
  final String location;
  final Map<String, dynamic> project;
  final List<dynamic> photos;
  final Map<String, dynamic> createdBy;
  final String createdAt;

  SiteUpdate({
    required this.id,
    required this.visitDate,
    required this.notes,
    required this.location,
    required this.project,
    required this.photos,
    required this.createdBy,
    required this.createdAt,
  });

  factory SiteUpdate.fromJson(Map<String, dynamic> json) {
    return SiteUpdate(
      id: json['id']?.toString() ?? 'N/A',
      visitDate: json['visit_date']?.toString() ?? 'N/A',
      notes: json['notes']?.toString() ?? 'N/A',
      location: json['location']?.toString() ?? 'N/A',
      project: json['project'] is Map<String, dynamic>
          ? json['project']
          : {},
      photos: json['photos'] is List
          ? json['photos']
          : [],
      createdBy: json['created_by'] is Map<String, dynamic>
          ? json['created_by']
          : {},
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}