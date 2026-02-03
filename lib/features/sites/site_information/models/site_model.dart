class SiteModel {
  final String id;
  final String title;
  final String name;
  final String type;
  final String location;
  final String contractor;
  final String supervisor;
  final String contactPhone;
  final String pmcName;
  final String pmcContact;
  final String status;
  final String priority;
  final String startDate;
  final String endDate;
  final String actualEndDate;
  final double progress;
  final List<String> milestones;

  SiteModel({
    required this.id,
    required this.title,
    required this.name,
    required this.type,
    required this.location,
    required this.contractor,
    required this.supervisor,
    required this.contactPhone,
    required this.pmcName,
    required this.pmcContact,
    required this.status,
    required this.priority,
    required this.startDate,
    required this.endDate,
    required this.actualEndDate,
    required this.progress,
    required this.milestones,
  });

  factory SiteModel.fromJson(Map<String, dynamic> json) {
    String buildingType = 'N/A';
    if (json['building_type'] != null &&
        json['building_type'] is List &&
        json['building_type'].isNotEmpty) {
      buildingType = json['building_type'][0]['name'] ?? 'N/A';
    }

    double progress = 0.0;
    if (json['physical_completion_percent'] != null) {
      progress = double.tryParse(json['physical_completion_percent'].toString()) ?? 0.0;
      progress = progress / 100.0;
    }

    return SiteModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? 'N/A',
      name: json['title'] ?? 'N/A',
      type: buildingType,
      location: json['address'] ?? 'N/A',
      contractor: json['contractor']?['name'] ?? 'N/A',
      supervisor: json['contractor']?['contact_person'] ?? 'N/A',
      contactPhone: json['contractor']?['contact_phone'] ?? 'N/A',
      pmcName: json['pmc']?['name'] ?? 'N/A',
      pmcContact: json['pmc']?['contact_person'] ?? 'N/A',
      status: json['phase']?.toString().trim().toUpperCase() ?? 'N/A',
      priority: 'Medium',
      startDate: json['work_order_date'] ?? 'N/A',
      endDate: json['expected_end_date'] ?? 'N/A',
      actualEndDate: json['actual_end_date'] ?? 'N/A',
      progress: progress,
      milestones: [], // Parsing milestones is empty in original code
    );
  }
}
