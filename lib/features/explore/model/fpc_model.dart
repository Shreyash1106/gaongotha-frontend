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
    final fullName = '$firstName $lastName'.trim();
    final nameVal = fullName.isNotEmpty
        ? fullName
        : (json['company_name']?.toString() ?? json['name']?.toString() ?? 'FPC ${json['id'] ?? ''}');

    final catRaw = json['categories'];
    List<String> cats = [];
    if (catRaw is List) {
      cats = catRaw.map((e) {
        if (e is Map) return e['name']?.toString() ?? e['category_name']?.toString() ?? '';
        return e?.toString() ?? '';
      }).where((s) => s.isNotEmpty).toList();
    }

    return FpcModel(
      id: json['id']?.toString() ?? json['fpc_id']?.toString() ?? '',
      userId: userMap['id']?.toString() ?? json['user_id']?.toString(),
      name: nameVal,
      region: json['region']?.toString() ?? json['address']?.toString() ?? json['location']?.toString() ?? 'India',
      totalTrades: (json['total_trades'] as num?)?.toInt() ?? (json['trades_count'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? (json['reviews'] as num?)?.toInt() ?? 0,
      categories: cats,
      isVerified: json['is_verified'] == true || json['status'] == 'APPROVED',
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
      };
}
