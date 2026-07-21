class FarmerModel {
  final String id;
  final String userId;
  final String name;
  final String? phone;
  final String? address;
  final String? farmType;
  final double rating;
  final int reviewCount;
  final bool isVerified;
  final String? profileImage;

  FarmerModel({
    required this.id,
    required this.userId,
    required this.name,
    this.phone,
    this.address,
    this.farmType,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isVerified = false,
    this.profileImage,
  });

  factory FarmerModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'])
        : <String, dynamic>{};

    final firstName = userMap['first_name']?.toString() ??
        json['first_name']?.toString() ??
        '';
    final lastName = userMap['last_name']?.toString() ??
        json['last_name']?.toString() ??
        '';
    final fullName = "$firstName $lastName".trim();

    final nameVal = fullName.isNotEmpty
        ? fullName
        : (userMap['name']?.toString() ??
            json['name']?.toString() ??
            'Farmer ${json['id'] ?? ''}');

    final uId = json['user_id']?.toString() ??
        userMap['id']?.toString() ??
        json['id']?.toString() ??
        '';
    final pId = json['id']?.toString() ?? uId;

    num? parseNum(dynamic val) {
      if (val == null) return null;
      if (val is num) return val;
      return num.tryParse(val.toString());
    }

    final num? rNum = parseNum(json['rating'] ?? json['average_rating'] ?? userMap['rating']);
    final num? revNum = parseNum(json['review_count'] ?? json['total_ratings'] ?? json['reviews'] ?? json['reviews_count'] ?? userMap['review_count'] ?? userMap['total_ratings']);

    final statusStr = json['status']?.toString().toLowerCase();
    final isVer = json['is_verified'] == true ||
        userMap['is_verified'] == true ||
        statusStr == 'active' ||
        statusStr == 'approved';

    return FarmerModel(
      id: pId,
      userId: uId,
      name: nameVal,
      phone: userMap['mobile']?.toString() ??
          userMap['phone']?.toString() ??
          json['phone_number']?.toString(),
      address: json['address']?.toString() ?? userMap['address']?.toString(),
      farmType: json['farm_type']?.toString(),
      rating: rNum?.toDouble() ?? 0.0,
      reviewCount: revNum?.toInt() ?? 0,
      isVerified: isVer,
      profileImage: userMap['profile_image']?.toString() ?? json['profile_image']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'name': name,
        'rating': rating,
        'review_count': reviewCount,
        'is_verified': isVerified,
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
        if (farmType != null) 'farm_type': farmType,
        if (profileImage != null) 'profile_image': profileImage,
      };
}
