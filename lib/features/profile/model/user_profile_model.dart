class ProfileUserModel {
  String? message;
  User? user;

  ProfileUserModel({this.message, this.user});

  factory ProfileUserModel.fromJson(Map<String, dynamic> json) => ProfileUserModel(
        message: json["message"]?.toString(),
        user: json["user"] == null ? null : User.fromJson(json["user"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "user": user?.toJson(),
      };
}

class User {
  String? id;
  String? title;
  String? firstName;
  String? middleName;
  String? lastName;
  String? email;
  String? phone;
  String? status;
  String? gender;
  DateTime? dateOfBirth;
  String? profileImage;
  List<UserMapping>? userMappings;
  List<UserEmergencyContact>? userEmergencyContacts;
  List<UserLocationDepartment>? userLocationDepartment;
  bool? isManager;
  UserHrmsConfiguration? userHrmsConfiguration;
  UserPersonalDetails? personalDetails;

  // Role and profile fields for Gaon Gotha role-based profiles
  String? role;

  // FPC Specific fields
  String? companyName;
  String? registrationNumber;
  String? gstNumber;
  String? contactPerson;
  String? contactNumber;
  String? officeAddress;
  String? operatingState;
  String? approvalStatus;
  dynamic rating;

  // Farmer Specific fields
  int? experienceYears;
  String? farmType;
  String? address;
  String? adharId;
  String? uploadAdharPhoto;

  // Buyer Specific fields
  String? dob;
  String? occupation;
  String? aadhaarNumber;
  String? panNumber;
  String? kycStatus;
  bool? kycVerified;

  User({
    this.id,
    this.title,
    this.firstName,
    this.middleName,
    this.lastName,
    this.email,
    this.phone,
    this.status,
    this.gender,
    this.dateOfBirth,
    this.profileImage,
    this.userMappings,
    this.userEmergencyContacts,
    this.userLocationDepartment,
    this.isManager,
    this.userHrmsConfiguration,
    this.personalDetails,
    this.role,
    this.companyName,
    this.registrationNumber,
    this.gstNumber,
    this.contactPerson,
    this.contactNumber,
    this.officeAddress,
    this.operatingState,
    this.approvalStatus,
    this.rating,
    this.experienceYears,
    this.farmType,
    this.address,
    this.adharId,
    this.uploadAdharPhoto,
    this.dob,
    this.occupation,
    this.aadhaarNumber,
    this.panNumber,
    this.kycStatus,
    this.kycVerified,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"]?.toString(),
        title: json["title"]?.toString(),
        firstName: json["first_name"]?.toString(),
        middleName: json["middle_name"]?.toString(),
        lastName: json["last_name"]?.toString(),
        email: json["email"]?.toString(),
        phone: (json["phone"] ?? json["phone_no"] ?? json["phone_number"] ?? json["mobile"] ?? json["contact"])?.toString(),
        status: json["status"]?.toString(),
        gender: json["gender"]?.toString(),
        dateOfBirth: (json["date_of_birth"] ?? json["dob"]) == null
            ? null
            : DateTime.tryParse((json["date_of_birth"] ?? json["dob"]).toString()),
        profileImage: json["profile_image"]?.toString(),
        userMappings: json["user_mappings"] == null || json["user_mappings"] is! List
            ? []
            : (json["user_mappings"] as List)
                .where((x) => x != null && x is Map<String, dynamic>)
                .map((x) => UserMapping.fromJson(x as Map<String, dynamic>))
                .toList(),
        userEmergencyContacts: json["user_emergency_contacts"] == null || json["user_emergency_contacts"] is! List
            ? []
            : (json["user_emergency_contacts"] as List)
                .where((x) => x != null && x is Map<String, dynamic>)
                .map((x) => UserEmergencyContact.fromJson(x as Map<String, dynamic>))
                .toList(),
        userLocationDepartment: json["user_location_department"] == null || json["user_location_department"] is! List
            ? []
            : (json["user_location_department"] as List)
                .where((x) => x != null && x is Map<String, dynamic>)
                .map((x) => UserLocationDepartment.fromJson(x as Map<String, dynamic>))
                .toList(),
        isManager: json["is_manager"] == true,
        userHrmsConfiguration: json["user_hrms_configuration"] is Map<String, dynamic>
            ? UserHrmsConfiguration.fromJson(json["user_hrms_configuration"])
            : null,
        personalDetails: json["personal_details"] is Map<String, dynamic>
            ? UserPersonalDetails.fromJson(json["personal_details"])
            : (json["address"] != null ? UserPersonalDetails(address: json["address"].toString()) : null),
        role: json["role"]?.toString(),
        companyName: json["company_name"]?.toString(),
        registrationNumber: json["registration_number"]?.toString(),
        gstNumber: json["gst_number"]?.toString(),
        contactPerson: json["contact_person"]?.toString(),
        contactNumber: json["contact_number"]?.toString(),
        officeAddress: json["office_address"]?.toString(),
        operatingState: json["operating_state"]?.toString(),
        approvalStatus: json["approval_status"]?.toString(),
        rating: json["rating"],
        experienceYears: json["experience_years"] is int
            ? json["experience_years"]
            : int.tryParse(json["experience_years"]?.toString() ?? ''),
        farmType: json["farm_type"]?.toString(),
        address: json["address"]?.toString(),
        adharId: (json["adhar_id"] ?? json["adharNumber"])?.toString(),
        uploadAdharPhoto: (json["upload_adhar_photo"] ?? json["upload_aadhaar_photo"])?.toString(),
        dob: (json["dob"] ?? json["date_of_birth"])?.toString(),
        occupation: (json["occupation"] ?? json["buyer_occupation"] ?? json["work"] ?? json["profession"])?.toString(),
        aadhaarNumber: (json["aadhaar_number"] ?? json["aadhaarNumber"] ?? json["adhar_id"] ?? json["adhar_number"] ?? json["aadhaar"])?.toString(),
        panNumber: (json["pan_number"] ?? json["panNumber"] ?? json["pan"])?.toString(),
        kycStatus: (json["kyc_status"] ?? json["kycStatus"] ?? json["status"] ?? json["approval_status"])?.toString(),
        kycVerified: json["kyc_verified"] is bool
            ? json["kyc_verified"]
            : (json["kycVerified"] is bool
                ? json["kycVerified"]
                : (json["kyc_verified"]?.toString().toLowerCase() == 'true' ||
                    json["kycVerified"]?.toString().toLowerCase() == 'true' ||
                    json["is_verified"] == true ||
                    json["status"]?.toString().toLowerCase() == 'completed' ||
                    json["status"]?.toString().toLowerCase() == 'approved')),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "title": title,
        "first_name": firstName,
        "middle_name": middleName,
        "last_name": lastName,
        "email": email,
        "phone": phone,
        "status": status,
        "gender": gender,
        "date_of_birth": dateOfBirth?.toIso8601String(),
        "profile_image": profileImage,
        "user_mappings": userMappings?.map((x) => x.toJson()).toList(),
        "user_emergency_contacts":
            userEmergencyContacts?.map((x) => x.toJson()).toList(),
        "user_location_department":
            userLocationDepartment?.map((x) => x.toJson()).toList(),
        "is_manager": isManager,
        "user_hrms_configuration": userHrmsConfiguration?.toJson(),
        "personal_details": personalDetails?.toJson(),
        "role": role,
        "company_name": companyName,
        "registration_number": registrationNumber,
        "gst_number": gstNumber,
        "contact_person": contactPerson,
        "contact_number": contactNumber,
        "office_address": officeAddress,
        "operating_state": operatingState,
        "approval_status": approvalStatus,
        "rating": rating,
        "experience_years": experienceYears,
        "farm_type": farmType,
        "address": address,
        "adhar_id": adharId,
        "upload_adhar_photo": uploadAdharPhoto,
        "dob": dob,
        "occupation": occupation,
        "aadhaar_number": aadhaarNumber,
        "pan_number": panNumber,
        "kyc_status": kycStatus,
        "kyc_verified": kycVerified,
      };
}

class UserPersonalDetails {
  String? id;
  String? houseNo;
  String? address;
  String? city;
  String? state;
  String? pinCode;

  UserPersonalDetails({
    this.id,
    this.houseNo,
    this.address,
    this.city,
    this.state,
    this.pinCode,
  });

  factory UserPersonalDetails.fromJson(Map<String, dynamic> json) =>
      UserPersonalDetails(
        id: json["id"]?.toString(),
        houseNo: (json["house_no"] ?? json["house_number"] ?? json["address_line1"])?.toString(),
        address: (json["address"] ?? json["full_address"] ?? json["street"])?.toString(),
        city: (json["city"] ?? json["village"] ?? json["taluka"])?.toString(),
        state: json["state"]?.toString(),
        pinCode: (json["pin_code"] ?? json["pincode"] ?? json["zip_code"])?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "house_no": houseNo,
        "address": address,
        "city": city,
        "state": state,
        "pin_code": pinCode,
      };
}

class UserHrmsConfiguration {
  String? id;
  String? userId;
  String? clientId;
  bool? isMachinePunch;
  bool? isGeofencing;
  bool? isIpAddressBased;
  bool? isOfficeIpAddressBased;
  bool? isRemote;
  bool? isRemoteTracker;

  UserHrmsConfiguration({
    this.id,
    this.userId,
    this.clientId,
    this.isMachinePunch,
    this.isGeofencing,
    this.isIpAddressBased,
    this.isOfficeIpAddressBased,
    this.isRemote,
    this.isRemoteTracker,
  });

  factory UserHrmsConfiguration.fromJson(Map<String, dynamic> json) =>
      UserHrmsConfiguration(
        id: json["id"]?.toString(),
        userId: json["user_id"]?.toString(),
        clientId: json["client_id"]?.toString(),
        isMachinePunch: json["is_machine_punch"] == true,
        isGeofencing: json["is_geofencing"] == true,
        isIpAddressBased: json["is_ip_address_based"] == true,
        isOfficeIpAddressBased: json["is_office_ip_address_based"] == true,
        isRemote: json["is_remote"] == true,
        isRemoteTracker: json["is_remote_tracker"] == true,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "is_machine_punch": isMachinePunch,
        "is_geofencing": isGeofencing,
        "is_ip_address_based": isIpAddressBased,
        "is_office_ip_address_based": isOfficeIpAddressBased,
        "is_remote": isRemote,
        "is_remote_tracker": isRemoteTracker,
      };
}

class UserMapping {
  String? id;
  String? userId;
  String? clientId;
  String? roleId;
  String? status;
  String? workType;
  String? employeeId;
  String? designation;
  DateTime? joiningDate;
  String? manager;
  Role? role;
  Managers? managers;
  bool? isMachinePunch;
  bool? isGeofencing;
  bool? isIpAddressBased;
  bool? isOfficeIpAddressBased;
  bool? isRemote;
  int? userAvailability;
  List<UserShift>? userShift;
  Shift? shift;
  UserMappingLocation? location;
  Department? department;
  Client? client;

  UserMapping({
    this.id,
    this.userId,
    this.clientId,
    this.roleId,
    this.status,
    this.workType,
    this.employeeId,
    this.designation,
    this.joiningDate,
    this.manager,
    this.role,
    this.managers,
    this.isMachinePunch,
    this.isGeofencing,
    this.isIpAddressBased,
    this.isOfficeIpAddressBased,
    this.isRemote,
    this.userAvailability,
    this.userShift,
    this.shift,
    this.location,
    this.department,
    this.client,
  });

  factory UserMapping.fromJson(Map<String, dynamic> json) => UserMapping(
        id: json["id"]?.toString(),
        userId: json["user_id"]?.toString(),
        clientId: json["client_id"]?.toString(),
        roleId: json["role_id"]?.toString(),
        status: json["status"]?.toString(),
        workType: json["work_type"]?.toString(),
        employeeId: json["employee_id"]?.toString(),
        designation: json["designation"]?.toString(),
        joiningDate: json["joining_date"] == null
            ? null
            : DateTime.tryParse(json["joining_date"].toString()),
        manager: json["manager"]?.toString(),
        role: json["role"] is Map<String, dynamic> ? Role.fromJson(json["role"]) : null,
        managers:
            json["managers"] is Map<String, dynamic> ? Managers.fromJson(json["managers"]) : null,
        isMachinePunch: json["is_machine_punch"] == true,
        isGeofencing: json["is_geofencing"] == true,
        isIpAddressBased: json["is_ip_address_based"] == true,
        isOfficeIpAddressBased: json["is_office_ip_address_based"] == true,
        isRemote: json["is_remote"] == true,
        userAvailability:
            int.tryParse(json["user_availability"]?.toString() ?? ""),
        userShift: json["user_shift"] == null || json["user_shift"] is! List
            ? []
            : (json["user_shift"] as List)
                .where((x) => x != null && x is Map<String, dynamic>)
                .map((x) => UserShift.fromJson(x as Map<String, dynamic>))
                .toList(),
        shift: json["shift"] is Map<String, dynamic> ? Shift.fromJson(json["shift"]) : null,
        location: json["location"] is Map<String, dynamic>
            ? UserMappingLocation.fromJson(json["location"])
            : null,
        department: json["department"] is Map<String, dynamic>
            ? Department.fromJson(json["department"])
            : null,
        client: json["client"] is Map<String, dynamic> ? Client.fromJson(json["client"]) : null,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "user_id": userId,
        "client_id": clientId,
        "role_id": roleId,
        "status": status,
        "work_type": workType,
        "employee_id": employeeId,
        "designation": designation,
        "joining_date": joiningDate?.toIso8601String(),
        "manager": manager,
        "role": role?.toJson(),
        "managers": managers?.toJson(),
        "is_machine_punch": isMachinePunch,
        "is_geofencing": isGeofencing,
        "is_ip_address_based": isIpAddressBased,
        "is_office_ip_address_based": isOfficeIpAddressBased,
        "is_remote": isRemote,
        "user_availability": userAvailability,
        "user_shift": userShift?.map((x) => x.toJson()).toList(),
        "shift": shift?.toJson(),
        "location": location?.toJson(),
        "department": department?.toJson(),
        "client": client?.toJson(),
      };
}

class UserMappingLocation {
  String? id;
  String? name;
  String? address;
  double? latitude;
  double? longitude;

  UserMappingLocation(
      {this.id, this.name, this.address, this.latitude, this.longitude});

  factory UserMappingLocation.fromJson(Map<String, dynamic> json) =>
      UserMappingLocation(
        id: json["id"]?.toString(),
        name: json["name"]?.toString(),
        address: json["address"]?.toString(),
        latitude: double.tryParse(json["latitude"]?.toString() ?? ""),
        longitude: double.tryParse(json["longitude"]?.toString() ?? ""),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "address": address,
        "latitude": latitude,
        "longitude": longitude,
      };
}

class UserShift {
  String? shiftId;
  Shift? shift;

  UserShift({this.shiftId, this.shift});

  factory UserShift.fromJson(Map<String, dynamic> json) => UserShift(
        shiftId: json["shift_id"]?.toString(),
        shift: json["shift"] == null ? null : Shift.fromJson(json["shift"]),
      );

  Map<String, dynamic> toJson() => {
        "shift_id": shiftId,
        "shift": shift?.toJson(),
      };
}

class Shift {
  String? id;
  String? shiftType;
  bool? isOvernight;

  Shift({this.id, this.shiftType, this.isOvernight});

  factory Shift.fromJson(Map<String, dynamic> json) => Shift(
        id: json["id"]?.toString(),
        shiftType: json["shift_type"]?.toString(),
        isOvernight: json["is_overnight"] == true,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "shift_type": shiftType,
        "is_overnight": isOvernight,
      };
}

class UserEmergencyContact {
  String? name;
  String? relationship;
  String? phoneNumber;
  String? countryCode;

  UserEmergencyContact(
      {this.name, this.relationship, this.phoneNumber, this.countryCode});

  factory UserEmergencyContact.fromJson(Map<String, dynamic> json) =>
      UserEmergencyContact(
        name: json["name"]?.toString(),
        relationship: json["relationship"]?.toString(),
        phoneNumber: json["phone_number"]?.toString(),
        countryCode: json["country_code"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "relationship": relationship,
        "phone_number": phoneNumber,
        "country_code": countryCode,
      };
}

class UserLocationDepartment {
  UserLocationDepartmentLocation? location;
  Department? department;

  UserLocationDepartment({this.location, this.department});

  factory UserLocationDepartment.fromJson(Map<String, dynamic> json) =>
      UserLocationDepartment(
        location: json["location"] == null
            ? null
            : UserLocationDepartmentLocation.fromJson(json["location"]),
        department: json["department"] == null
            ? null
            : Department.fromJson(json["department"]),
      );

  Map<String, dynamic> toJson() => {
        "location": location?.toJson(),
        "department": department?.toJson(),
      };
}

class UserLocationDepartmentLocation {
  String? id;
  String? name;
  String? address;
  double? latitude;
  double? longitude;

  UserLocationDepartmentLocation(
      {this.id, this.name, this.address, this.latitude, this.longitude});

  factory UserLocationDepartmentLocation.fromJson(Map<String, dynamic> json) =>
      UserLocationDepartmentLocation(
        id: json["id"]?.toString(),
        name: json["name"]?.toString(),
        address: json["address"]?.toString(),
        latitude: double.tryParse(json["latitude"]?.toString() ?? ""),
        longitude: double.tryParse(json["longitude"]?.toString() ?? ""),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "address": address,
        "latitude": latitude,
        "longitude": longitude,
      };
}

class Department {
  String? id;
  String? name;

  Department({this.id, this.name});

  factory Department.fromJson(Map<String, dynamic> json) => Department(
        id: json["id"]?.toString(),
        name: json["name"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}

class Role {
  String? id;
  String? name;
  String? shortCode;
  String? description;
  bool? isSystem;

  Role({this.id, this.name, this.shortCode, this.description, this.isSystem});

  factory Role.fromJson(Map<String, dynamic> json) => Role(
        id: json["id"]?.toString(),
        name: json["name"]?.toString(),
        shortCode: json["short_code"]?.toString(),
        description: json["description"]?.toString(),
        isSystem: json["is_system"] == true,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "short_code": shortCode,
        "description": description,
        "is_system": isSystem,
      };
}

class Managers {
  String? id;
  String? firstName;
  String? lastName;

  Managers({this.id, this.firstName, this.lastName});

  factory Managers.fromJson(Map<String, dynamic> json) => Managers(
        id: json["id"]?.toString(),
        firstName: json["first_name"]?.toString(),
        lastName: json["last_name"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "first_name": firstName,
        "last_name": lastName,
      };
}

class Client {
  String? id;
  List<OrgnDetail>? orgnDetails;
  String? status;

  Client({this.id, this.orgnDetails, this.status});

  factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json["id"]?.toString(),
        orgnDetails: json["orgn_details"] == null || json["orgn_details"] is! List
            ? []
            : (json["orgn_details"] as List)
                .where((x) => x != null && x is Map<String, dynamic>)
                .map((x) => OrgnDetail.fromJson(x as Map<String, dynamic>))
                .toList(),
        status: json["status"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "orgn_details": orgnDetails?.map((x) => x.toJson()).toList(),
        "status": status,
      };
}

class OrgnDetail {
  String? orgnName;
  String? orgnType;
  String? logo;
  String? address;

  OrgnDetail({this.orgnName, this.orgnType, this.logo, this.address});

  factory OrgnDetail.fromJson(Map<String, dynamic> json) => OrgnDetail(
        orgnName: json["orgn_name"]?.toString(),
        orgnType: json["orgn_type"]?.toString(),
        logo: json["logo"]?.toString(),
        address: json["address"]?.toString(),
      );

  Map<String, dynamic> toJson() => {
        "orgn_name": orgnName,
        "orgn_type": orgnType,
        "logo": logo,
        "address": address,
      };
}