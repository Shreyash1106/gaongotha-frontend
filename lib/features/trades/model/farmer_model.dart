class FarmerModel {
  final String id;
  final String userId;
  final String name;
  final String? phone;
  final String? address;
  final String? farmType;

  FarmerModel({
    required this.id,
    required this.userId,
    required this.name,
    this.phone,
    this.address,
    this.farmType,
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

    return FarmerModel(
      id: pId,
      userId: uId,
      name: nameVal,
      phone: userMap['mobile']?.toString() ??
          userMap['phone']?.toString() ??
          json['phone_number']?.toString(),
      address: json['address']?.toString(),
      farmType: json['farm_type']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'name': name,
        if (phone != null) 'phone': phone,
        if (address != null) 'address': address,
        if (farmType != null) 'farm_type': farmType,
      };
}
