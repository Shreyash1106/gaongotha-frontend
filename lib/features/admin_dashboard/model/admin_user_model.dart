class AdminUserModel {
  final String id;
  final String? roleId;
  final String? firstName;
  final String? middleName;
  final String? lastName;
  final String? email;
  final String? mobile;
  final String? profileImage;
  final String? status;
  final bool? isVerified;
  final String? gender;
  final String? createdAt;
  final String? updatedAt;
  final AdminRoleModel? role;
  final AdminFarmerModel? farmer;
  final AdminFpcModel? fpc;

  AdminUserModel({
    required this.id,
    this.roleId,
    this.firstName,
    this.middleName,
    this.lastName,
    this.email,
    this.mobile,
    this.profileImage,
    this.status,
    this.isVerified,
    this.gender,
    this.createdAt,
    this.updatedAt,
    this.role,
    this.farmer,
    this.fpc,
  });

  String get fullName {
    final parts = [firstName, middleName, lastName].where((p) => p != null && p.isNotEmpty);
    if (parts.isEmpty) return 'No Name';
    return parts.join(' ');
  }

  factory AdminUserModel.fromJson(Map<String, dynamic> json) {
    AdminRoleModel? roleObj;
    if (json['role'] != null) {
      if (json['role'] is Map<String, dynamic>) {
        roleObj = AdminRoleModel.fromJson(json['role'] as Map<String, dynamic>);
      } else if (json['role'] is String) {
        roleObj = AdminRoleModel(id: '', name: json['role'].toString());
      }
    } else if (json['role_name'] != null) {
      roleObj = AdminRoleModel(id: '', name: json['role_name'].toString());
    } else if (json['roleName'] != null) {
      roleObj = AdminRoleModel(id: '', name: json['roleName'].toString());
    } else if (json['user_type'] != null) {
      roleObj = AdminRoleModel(id: '', name: json['user_type'].toString());
    } else if (json['type'] != null) {
      roleObj = AdminRoleModel(id: '', name: json['type'].toString());
    } else if (json['role_id'] != null) {
      roleObj = AdminRoleModel(id: json['role_id'].toString(), name: json['role_id'].toString());
    }

    return AdminUserModel(
      id: json['id']?.toString() ?? '',
      roleId: json['role_id']?.toString() ?? json['roleId']?.toString(),
      firstName: json['first_name']?.toString() ?? json['firstName']?.toString(),
      middleName: json['middle_name']?.toString() ?? json['middleName']?.toString(),
      lastName: json['last_name']?.toString() ?? json['lastName']?.toString(),
      email: json['email']?.toString(),
      mobile: json['mobile']?.toString() ?? json['mobile_number']?.toString() ?? json['phoneNumber']?.toString(),
      profileImage: json['profile_image']?.toString() ?? json['profileImage']?.toString() ?? json['avatar']?.toString(),
      status: json['status']?.toString() ?? json['approval_status']?.toString() ?? 'active',
      isVerified: json['is_verified'] is bool ? json['is_verified'] : null,
      gender: json['gender']?.toString(),
      createdAt: json['createdAt']?.toString() ?? json['created_at']?.toString(),
      updatedAt: json['updatedAt']?.toString() ?? json['updated_at']?.toString(),
      role: roleObj,
      farmer: json['farmer'] != null && json['farmer'] is Map<String, dynamic> ? AdminFarmerModel.fromJson(json['farmer']) : null,
      fpc: json['fpc'] != null && json['fpc'] is Map<String, dynamic> ? AdminFpcModel.fromJson(json['fpc']) : null,
    );
  }
}

class AdminRoleModel {
  final String id;
  final String name;

  AdminRoleModel({required this.id, required this.name});

  factory AdminRoleModel.fromJson(Map<String, dynamic> json) {
    return AdminRoleModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}

class AdminFarmerModel {
  final String id;
  final String? userId;
  final String? status;
  final int? experienceYears;
  final String? farmType;
  final String? address;
  final String? approvalStatus;
  final String? adharId;
  final String? uploadAdharPhoto;

  AdminFarmerModel({
    required this.id,
    this.userId,
    this.status,
    this.experienceYears,
    this.farmType,
    this.address,
    this.approvalStatus,
    this.adharId,
    this.uploadAdharPhoto,
  });

  factory AdminFarmerModel.fromJson(Map<String, dynamic> json) {
    return AdminFarmerModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString(),
      status: json['status']?.toString(),
      experienceYears: json['experience_years'] is int
          ? json['experience_years']
          : int.tryParse(json['experience_years']?.toString() ?? ''),
      farmType: json['farm_type']?.toString(),
      address: json['address']?.toString(),
      approvalStatus: json['approval_status']?.toString(),
      adharId: json['adhar_id']?.toString(),
      uploadAdharPhoto: json['upload_adhar_photo']?.toString(),
    );
  }
}

class AdminFpcModel {
  final String id;
  final String? userId;
  final String? companyName;
  final String? gstNumber;
  final String? contactPerson;
  final String? operatingRegions;
  final String? approvalStatus;

  AdminFpcModel({
    required this.id,
    this.userId,
    this.companyName,
    this.gstNumber,
    this.contactPerson,
    this.operatingRegions,
    this.approvalStatus,
  });

  factory AdminFpcModel.fromJson(Map<String, dynamic> json) {
    return AdminFpcModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString(),
      companyName: json['company_name']?.toString() ?? json['name']?.toString(),
      gstNumber: json['gst_number']?.toString(),
      contactPerson: json['contact_person']?.toString(),
      operatingRegions: json['operating_regions']?.toString(),
      approvalStatus: json['approval_status']?.toString(),
    );
  }
}
