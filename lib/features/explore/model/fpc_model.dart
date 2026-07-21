class FpcModel {
  final String id;
  final String name;
  final String region;
  final int totalTrades;
  final double rating;
  final int reviewCount;
  final List<String> categories;
  final bool isVerified;
  final String? userId;
  final String? profileImage;
  final String? contactPerson;
  final String? contactNumber;
  final String? email;
  final String? registrationNumber;
  final String? gstNumber;
  final String? officeAddress;
  final String? operatingState;

  FpcModel({
    required this.id,
    required this.name,
    required this.region,
    required this.totalTrades,
    required this.rating,
    required this.reviewCount,
    required this.categories,
    required this.isVerified,
    this.userId,
    this.profileImage,
    this.contactPerson,
    this.contactNumber,
    this.email,
    this.registrationNumber,
    this.gstNumber,
    this.officeAddress,
    this.operatingState,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (name.isNotEmpty) {
      return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'FP';
  }

  factory FpcModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] is Map ? Map<String, dynamic>.from(json['user']) : <String, dynamic>{};
    final firstName = userMap['first_name']?.toString() ?? json['first_name']?.toString() ?? '';
    final lastName = userMap['last_name']?.toString() ?? json['last_name']?.toString() ?? '';
    final companyName = json['company_name']?.toString() ?? json['name']?.toString();
    
    final fullName = '$firstName $lastName'.trim();
    final nameVal = (companyName != null && companyName.isNotEmpty)
        ? companyName
        : (fullName.isNotEmpty ? fullName : 'FPC ${json['id'] ?? ''}');

    final officeAddr = json['office_address']?.toString() ?? json['address']?.toString();
    final opState = json['operating_state']?.toString() ?? json['region']?.toString() ?? json['location']?.toString();
    
    String regionVal = 'India';
    if (officeAddr != null && officeAddr.isNotEmpty && opState != null && opState.isNotEmpty) {
      regionVal = '${officeAddr[0].toUpperCase()}${officeAddr.substring(1)}, $opState';
    } else if (opState != null && opState.isNotEmpty) {
      regionVal = opState;
    } else if (officeAddr != null && officeAddr.isNotEmpty) {
      regionVal = officeAddr;
    }

    final catRaw = json['categories'];
    List<String> cats = [];
    if (catRaw is List) {
      cats = catRaw.map((e) {
        if (e is Map) return e['name']?.toString() ?? e['category_name']?.toString() ?? '';
        return e?.toString() ?? '';
      }).where((s) => s.isNotEmpty).toList();
    }

    final statusStr = json['status']?.toString().toLowerCase();
    final approvalStr = json['approval_status']?.toString().toLowerCase();
    final isVerifiedVal = json['is_verified'] == true ||
        statusStr == 'active' ||
        statusStr == 'approved' ||
        approvalStr == 'approved';

    num? parseNum(dynamic val) {
      if (val == null) return null;
      if (val is num) return val;
      return num.tryParse(val.toString());
    }

    final num? ratingNum = parseNum(json['rating'] ?? json['average_rating'] ?? userMap['rating']);
    final num? reviewsNum = parseNum(json['review_count'] ?? json['total_ratings'] ?? json['reviews']);
    final num? tradesNum = parseNum(json['total_trades'] ?? json['trades_count']);

    return FpcModel(
      id: json['id']?.toString() ?? json['fpc_id']?.toString() ?? '',
      userId: userMap['id']?.toString() ?? json['user_id']?.toString(),
      name: nameVal,
      region: regionVal,
      totalTrades: tradesNum != null ? tradesNum.toInt() : 0,
      rating: ratingNum != null ? ratingNum.toDouble() : 0.0,
      reviewCount: reviewsNum != null ? reviewsNum.toInt() : 0,
      categories: cats,
      isVerified: isVerifiedVal,
      profileImage: json['profile_image']?.toString(),
      contactPerson: json['contact_person']?.toString(),
      contactNumber: json['contact_number']?.toString() ?? json['phone_number']?.toString(),
      email: json['email']?.toString(),
      registrationNumber: json['registration_number']?.toString(),
      gstNumber: json['gst_number']?.toString(),
      officeAddress: officeAddr,
      operatingState: opState,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'region': region,
        'total_trades': totalTrades,
        'rating': rating,
        'review_count': reviewCount,
        'categories': categories,
        'is_verified': isVerified,
        if (userId != null) 'user_id': userId,
        if (profileImage != null) 'profile_image': profileImage,
        if (contactPerson != null) 'contact_person': contactPerson,
        if (contactNumber != null) 'contact_number': contactNumber,
        if (email != null) 'email': email,
        if (registrationNumber != null) 'registration_number': registrationNumber,
        if (gstNumber != null) 'gst_number': gstNumber,
        if (officeAddress != null) 'office_address': officeAddress,
        if (operatingState != null) 'operating_state': operatingState,
      };
}
