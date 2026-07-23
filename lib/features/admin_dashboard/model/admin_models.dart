class PendingFarmerModel {
  final String id;
  final String userId;
  final String fullName;
  final String mobileNumber;
  final String aadharNumber;
  final String dateOfBirth;
  final String village;
  final String category;
  final String experience;
  final String appliedDate;
  final String status; // 'pending', 'approved', 'rejected'
  final List<String> documentPhotos;
  final String? profileImage;

  PendingFarmerModel({
    required this.id,
    this.userId = '',
    required this.fullName,
    required this.mobileNumber,
    required this.aadharNumber,
    required this.dateOfBirth,
    required this.village,
    required this.category,
    required this.experience,
    required this.appliedDate,
    this.status = 'pending',
    this.documentPhotos = const [],
    this.profileImage,
  });

  factory PendingFarmerModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] is Map<String, dynamic> ? json['user'] as Map<String, dynamic> : {};
    final uId = json['user_id']?.toString() ?? userMap['id']?.toString() ?? json['id']?.toString() ?? '';

    final fname = json['first_name']?.toString() ?? userMap['first_name']?.toString() ?? '';
    final mname = json['middle_name']?.toString() ?? '';
    final lname = json['last_name']?.toString() ?? userMap['last_name']?.toString() ?? '';

    final nameParts = [fname, mname, lname].where((p) => p.isNotEmpty).toList();
    final name = nameParts.isNotEmpty ? nameParts.join(' ') : 'Farmer';

    final mobile = json['phone_number']?.toString() ?? userMap['mobile']?.toString() ?? 'N/A';
    final aadhar = (json['adhar_id'] != null && json['adhar_id'].toString().isNotEmpty) ? json['adhar_id'].toString() : 'N/A';
    final dob = (json['dob'] != null && json['dob'].toString().isNotEmpty) ? json['dob'].toString() : 'N/A';

    final rawAddress = json['address']?.toString() ?? '';
    final villageStr = rawAddress.isNotEmpty ? rawAddress : 'N/A';

    final categoryStr = (json['farm_type'] != null && json['farm_type'].toString().isNotEmpty) ? json['farm_type'].toString() : 'Dairy Farming';
    final expYears = json['experience_years']?.toString() ?? '0';
    final expStr = '$expYears Years';

    final createdAt = json['created_at']?.toString() ?? '';
    String appliedDateStr = 'N/A';
    if (createdAt.length >= 10) {
      appliedDateStr = createdAt.substring(0, 10);
    }

    final statusStr = json['approval_status']?.toString() ?? json['status']?.toString() ?? 'pending';

    final profileImg = userMap['profile_image']?.toString() ?? json['profile_image']?.toString();

    List<String> docs = [];
    final adharPhoto = json['upload_adhar_photo']?.toString();
    if (adharPhoto != null && adharPhoto.isNotEmpty) {
      docs.add(adharPhoto);
    }

    return PendingFarmerModel(
      id: json['id']?.toString() ?? '',
      userId: uId,
      fullName: name,
      mobileNumber: mobile,
      aadharNumber: aadhar,
      dateOfBirth: dob,
      village: villageStr,
      category: categoryStr,
      experience: expStr,
      appliedDate: appliedDateStr,
      status: statusStr,
      documentPhotos: docs,
      profileImage: profileImg,
    );
  }
}

class PendingFpcModel {
  final String id;
  final String userId;
  final String companyName;
  final String registrationNo;
  final String gstNumber;
  final String contactPerson;
  final String mobileNumber;
  final String email;
  final String region;
  final String categories;
  final String appliedDate;
  final String status; // 'pending', 'approved', 'rejected'
  final List<String> documentPhotos;
  final String? logoUrl;
  final int farmerCount;
  final int tradeCount;

  PendingFpcModel({
    required this.id,
    this.userId = '',
    required this.companyName,
    required this.registrationNo,
    required this.gstNumber,
    required this.contactPerson,
    required this.mobileNumber,
    required this.email,
    required this.region,
    required this.categories,
    required this.appliedDate,
    this.status = 'pending',
    this.documentPhotos = const [],
    this.logoUrl,
    this.farmerCount = 0,
    this.tradeCount = 0,
  });

  factory PendingFpcModel.fromJson(Map<String, dynamic> json) {
    final uId = json['user_id']?.toString() ?? json['id']?.toString() ?? '';
    final company = json['company_name']?.toString() ?? 'FPC Company';
    final regNo = json['registration_number']?.toString() ?? 'N/A';
    final gst = json['gst_number']?.toString() ?? 'N/A';

    final fname = json['first_name']?.toString() ?? '';
    final lname = json['last_name']?.toString() ?? '';
    final contact = json['contact_person']?.toString() ?? "$fname $lname".trim();
    final person = contact.isNotEmpty ? contact : 'Contact Person';

    final mobile = json['contact_number']?.toString() ?? json['phone_number']?.toString() ?? 'N/A';
    final mail = json['email']?.toString() ?? 'N/A';

    final addr = json['office_address']?.toString() ?? '';
    final state = json['operating_state']?.toString() ?? '';
    final regParts = [addr, state].where((s) => s.isNotEmpty).toList();
    final regStr = regParts.isNotEmpty ? regParts.join(', ') : 'N/A';

    final createdAt = json['createdAt']?.toString() ?? json['created_at']?.toString() ?? '';
    String appliedDateStr = 'N/A';
    if (createdAt.length >= 10) {
      appliedDateStr = createdAt.substring(0, 10);
    }

    final statusStr = json['approval_status']?.toString() ?? json['status']?.toString() ?? 'pending';
    final logo = json['profile_image']?.toString();

    return PendingFpcModel(
      id: json['id']?.toString() ?? '',
      userId: uId,
      companyName: company,
      registrationNo: regNo,
      gstNumber: gst,
      contactPerson: person,
      mobileNumber: mobile,
      email: mail,
      region: regStr,
      categories: 'Organic Farming',
      appliedDate: appliedDateStr,
      status: statusStr,
      logoUrl: logo,
    );
  }
}

class TradeManagementModel {
  final String id;
  final String title;
  final String batchOrSeason;
  final String fpcName;
  final String status; // 'running', 'open', 'completed'
  final double bookedPercentage;
  final String category;
  final String location;
  final String quantity;
  final String price;
  final String imageUrl;

  TradeManagementModel({
    required this.id,
    required this.title,
    required this.batchOrSeason,
    required this.fpcName,
    required this.status,
    required this.bookedPercentage,
    required this.category,
    required this.location,
    required this.quantity,
    required this.price,
    required this.imageUrl,
  });
}

class MarketplaceProductAdminModel {
  final String id;
  final String name;
  final String unitSpec;
  final int stock;
  final double price;
  final String status; // 'active', 'inactive'
  final String imageUrl;

  MarketplaceProductAdminModel({
    required this.id,
    required this.name,
    required this.unitSpec,
    required this.stock,
    required this.price,
    required this.status,
    required this.imageUrl,
  });

  factory MarketplaceProductAdminModel.fromJson(Map<String, dynamic> json) {
    return MarketplaceProductAdminModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['product_name']?.toString() ?? 'Product',
      unitSpec: json['unit_spec']?.toString() ?? json['unit']?.toString() ?? '1 unit',
      stock: int.tryParse(json['stock']?.toString() ?? '0') ?? 0,
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      status: json['status']?.toString() ?? 'active',
      imageUrl: json['image_url']?.toString() ?? json['image']?.toString() ?? '',
    );
  }
}

class AdminOrderModel {
  final String id;
  final String orderNo;
  final String customerName;
  final String dateTime;
  final double amount;
  final String status; // 'pending', 'processing', 'completed', 'cancelled'

  AdminOrderModel({
    required this.id,
    required this.orderNo,
    required this.customerName,
    required this.dateTime,
    required this.amount,
    required this.status,
  });

  factory AdminOrderModel.fromJson(Map<String, dynamic> json) {
    return AdminOrderModel(
      id: json['id']?.toString() ?? '',
      orderNo: json['order_no']?.toString() ?? json['order_number']?.toString() ?? json['id']?.toString() ?? '',
      customerName: json['customer_name']?.toString() ?? json['user_name']?.toString() ?? 'Customer',
      dateTime: json['date_time']?.toString() ?? json['created_at']?.toString() ?? 'N/A',
      amount: double.tryParse(json['amount']?.toString() ?? json['total_price']?.toString() ?? '0') ?? 0.0,
      status: json['status']?.toString() ?? 'pending',
    );
  }
}

class WithdrawalRequestModel {
  final String id;
  final String name;
  final String requesterType; // 'farmer', 'fpc'
  final String date;
  final double amount;
  final String status; // 'pending', 'approved', 'rejected'

  WithdrawalRequestModel({
    required this.id,
    required this.name,
    required this.requesterType,
    required this.date,
    required this.amount,
    this.status = 'pending',
  });

  factory WithdrawalRequestModel.fromJson(Map<String, dynamic> json) {
    return WithdrawalRequestModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['user_name']?.toString() ?? 'User',
      requesterType: json['requester_type']?.toString() ?? json['role']?.toString() ?? 'farmer',
      date: json['date']?.toString() ?? json['created_at']?.toString() ?? 'N/A',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      status: json['status']?.toString() ?? 'pending',
    );
  }
}

class AuditLogModel {
  final String id;
  final String adminName;
  final String actionDescription;
  final String dateTime;

  AuditLogModel({
    required this.id,
    required this.adminName,
    required this.actionDescription,
    required this.dateTime,
  });

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    return AuditLogModel(
      id: json['id']?.toString() ?? '',
      adminName: json['admin_name']?.toString() ?? json['user_name']?.toString() ?? 'Admin',
      actionDescription: json['action_description']?.toString() ?? json['action']?.toString() ?? '',
      dateTime: json['date_time']?.toString() ?? json['created_at']?.toString() ?? 'N/A',
    );
  }
}

class RecentActivityModel {
  final String id;
  final String title;
  final String subtitle;
  final String timeText;
  final String iconType; // 'farmer_approved', 'fpc_rejected', 'trade_created', 'order_delivered'

  RecentActivityModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timeText,
    required this.iconType,
  });

  factory RecentActivityModel.fromJson(Map<String, dynamic> json) {
    String titleStr = json['title']?.toString() ??
        json['activity_type']?.toString() ??
        json['action']?.toString() ??
        json['type']?.toString() ??
        json['user_name']?.toString() ??
        json['userName']?.toString() ??
        'Activity';

    String subStr = json['subtitle']?.toString() ??
        json['description']?.toString() ??
        json['details']?.toString() ??
        json['message']?.toString() ??
        '';

    String timeStr = json['time_text']?.toString() ??
        json['created_at']?.toString() ??
        json['createdAt']?.toString() ??
        json['timestamp']?.toString() ??
        'Recently';
    if (timeStr.contains('T')) {
      timeStr = timeStr.split('T').first;
    }

    String iconStr = json['icon_type']?.toString() ??
        json['icon']?.toString() ??
        'farmer_approved';

    return RecentActivityModel(
      id: json['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: titleStr,
      subtitle: subStr,
      timeText: timeStr,
      iconType: iconStr,
    );
  }
}
