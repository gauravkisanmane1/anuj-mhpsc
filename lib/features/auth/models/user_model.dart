class UserModel {
  final String id;
  final String userId;
  final String name;
  final String designation;
  final String userType;
  final String? mobileNumber;
  final String? email;
  final String? role;
  final String? department;

  UserModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.designation,
    required this.userType,
    this.mobileNumber,
    this.email,
    this.role,
    this.department,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Logic to determine name from various fields
    String userName = 'User';
    if (json['name'] != null) {
      userName = json['name'].toString();
    } else if (json['first_name'] != null && json['last_name'] != null) {
      userName = '${json['first_name']} ${json['last_name']}';
    } else if (json['first_name'] != null) {
      userName = json['first_name'].toString();
    }

    return UserModel(
      id: json['id'].toString(),
      userId: json['user_id']?.toString() ?? '',
      name: userName,
      designation: json['designation']?.toString() ?? 'Engineer',
      userType: json['user_type']?.toString().toUpperCase() ?? 'REGIONAL',
      mobileNumber: json['mobile_number']?.toString(),
      email: json['email']?.toString(),
      role: json['role']?.toString(),
      department: json['department']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'designation': designation,
      'user_type': userType,
      'mobile_number': mobileNumber,
      'email': email,
      'role': role,
      'department': department,
    };
  }
}
