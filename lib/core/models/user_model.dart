enum UserRole {
  buyer,
  farmer,
  fpc,
  admin,
}

class UserProfile {
  final String? fullName;
  final String? dateOfBirth;
  final String? gender;
  final String? city;
  final String? aadhaarNumber;
  final String? category;
  final String? agencyName;
  final String? gstNumber;
  final String? contactPerson;
  final List<String>? operatingRegions;
  final List<String>? categoriesHandled;

  const UserProfile({
    this.fullName,
    this.dateOfBirth,
    this.gender,
    this.city,
    this.aadhaarNumber,
    this.category,
    this.agencyName,
    this.gstNumber,
    this.contactPerson,
    this.operatingRegions,
    this.categoriesHandled,
  });
}

class User {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final bool isKycVerified;
  final UserRole role;
  final UserProfile? profile;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    this.isKycVerified = false,
    this.role = UserRole.buyer,
    this.profile,
  });
}
