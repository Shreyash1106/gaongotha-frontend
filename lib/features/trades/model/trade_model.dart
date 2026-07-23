class TradeModel {
  final String id;
  final String tradeCode;
  final String title;
  final String description;
  final String? categoryId;
  final String? farmerId;
  final String? farmerName;
  final String? buyerName;
  final String? fpcId;
  final String? fpcName;
  final String? location;
  final String lotIdentifier;
  final String productionType;
  final String breedOrVariety;
  final String feedType;
  final dynamic estimatedYieldRaw;
  final dynamic quantityRaw;
  final String unit;
  final dynamic durationDaysRaw;
  final dynamic inputAdvanceRaw;
  final dynamic estimatedMarketPriceRaw;
  final dynamic bookingPercentageRaw;
  final dynamic totalSlotsRaw;
  final dynamic bookedSlotsRaw;
  final String? bookingStartDate;
  final String? bookingEndDate;
  final String? productionStartDate;
  final String? expectedSaleDate;
  final String tradeStatus; // 'OPEN', 'CLOSED', 'GROWING', etc.
  final String? termsAndConditions;
  final String? ownershipDisclaimer;
  final String? riskDisclaimer;
  final bool isActive;
  final String? createdBy;
  final String? createdAt;
  final String? updatedAt;
  final String? coverImage;
  final String? thumbnail;
  final List<String> images;
  final List<String> documents;
  final String? farmShedLocation;
  final String? villageArea;
  final String? district;
  final String? state;
  final String? pincode;
  final String? currency;
  final String? vaccinationPlan;
  final String? otherSpecifications;
  final double rating;

  TradeModel({
    required this.id,
    required this.tradeCode,
    required this.title,
    required this.description,
    this.categoryId,
    this.farmerId,
    this.farmerName,
    this.buyerName,
    this.fpcId,
    this.fpcName,
    this.location,
    required this.lotIdentifier,
    required this.productionType,
    required this.breedOrVariety,
    required this.feedType,
    this.estimatedYieldRaw,
    this.quantityRaw,
    required this.unit,
    this.durationDaysRaw,
    this.inputAdvanceRaw,
    this.estimatedMarketPriceRaw,
    this.bookingPercentageRaw,
    this.totalSlotsRaw,
    this.bookedSlotsRaw,
    this.bookingStartDate,
    this.bookingEndDate,
    this.productionStartDate,
    this.expectedSaleDate,
    required this.tradeStatus,
    this.termsAndConditions,
    this.ownershipDisclaimer,
    this.riskDisclaimer,
    required this.isActive,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.coverImage,
    this.thumbnail,
    this.images = const [],
    this.documents = const [],
    this.farmShedLocation,
    this.villageArea,
    this.district,
    this.state,
    this.pincode,
    this.currency,
    this.vaccinationPlan,
    this.otherSpecifications,
    this.rating = 0.0,
  });

  // Helper numeric getters handling both String ("500.00") and num (500)
  double get estimatedYield {
    if (estimatedYieldRaw is num) return (estimatedYieldRaw as num).toDouble();
    if (estimatedYieldRaw != null) return double.tryParse(estimatedYieldRaw.toString()) ?? 0.0;
    return 0.0;
  }

  double get quantity {
    if (quantityRaw is num) return (quantityRaw as num).toDouble();
    if (quantityRaw != null) return double.tryParse(quantityRaw.toString()) ?? 0.0;
    return 0.0;
  }

  int get durationDays {
    if (durationDaysRaw is num) return (durationDaysRaw as num).toInt();
    if (durationDaysRaw != null) return int.tryParse(durationDaysRaw.toString()) ?? 0;
    return 0;
  }

  double get inputAdvance {
    if (inputAdvanceRaw is num) return (inputAdvanceRaw as num).toDouble();
    if (inputAdvanceRaw != null) return double.tryParse(inputAdvanceRaw.toString()) ?? 0.0;
    return 0.0;
  }

  double get estimatedMarketPrice {
    if (estimatedMarketPriceRaw is num) return (estimatedMarketPriceRaw as num).toDouble();
    if (estimatedMarketPriceRaw != null) return double.tryParse(estimatedMarketPriceRaw.toString()) ?? 0.0;
    return 0.0;
  }

  double get bookingPercentage {
    if (bookingPercentageRaw is num) {
      double val = (bookingPercentageRaw as num).toDouble();
      return val > 1 ? val / 100.0 : val;
    }
    if (bookingPercentageRaw != null) {
      double? val = double.tryParse(bookingPercentageRaw.toString());
      if (val != null) return val > 1 ? val / 100.0 : val;
    }
    return 0.0;
  }

  int get totalSlots {
    if (totalSlotsRaw is num) return (totalSlotsRaw as num).toInt();
    if (totalSlotsRaw != null) return int.tryParse(totalSlotsRaw.toString()) ?? 10;
    return 10;
  }

  int get bookedSlots {
    if (bookedSlotsRaw is num) return (bookedSlotsRaw as num).toInt();
    if (bookedSlotsRaw != null) return int.tryParse(bookedSlotsRaw.toString()) ?? 0;
    return 0;
  }

  int get slotsRemaining => (totalSlots - bookedSlots).clamp(0, totalSlots);

  factory TradeModel.fromJson(Map<String, dynamic> json) {
    List<String> parsedImages = [];
    if (json['images'] is List) {
      parsedImages = (json['images'] as List).map((e) => e.toString()).toList();
    }

    List<String> parsedDocuments = [];
    if (json['documents'] is List) {
      parsedDocuments = (json['documents'] as List).map((e) => e.toString()).toList();
    }

    String? parsedLocation = json['location']?.toString() ?? json['pickup_location']?.toString() ?? (json['farmer'] is Map ? json['farmer']['address']?.toString() : null);
    if (parsedLocation == null || parsedLocation.trim().isEmpty) {
      final locParts = [
        json['farm_shed_location']?.toString(),
        json['village_area']?.toString(),
        json['district']?.toString(),
        json['state']?.toString(),
        json['pincode']?.toString(),
      ].where((e) => e != null && e.trim().isNotEmpty).toList();
      if (locParts.isNotEmpty) {
        parsedLocation = locParts.join(', ');
      }
    }

    String? parsedFarmerName = json['farmer_name']?.toString() ??
        json['farmer_partner_name']?.toString() ??
        (json['farmer'] is Map
            ? (json['farmer']['name']?.toString() ??
                json['farmer']['full_name']?.toString() ??
                json['farmer']['farmer_name']?.toString() ??
                ((json['farmer']['first_name']?.toString() ?? '') + ' ' + (json['farmer']['last_name']?.toString() ?? '')).trim())
            : null);
    if (parsedFarmerName != null && parsedFarmerName.trim().isEmpty) parsedFarmerName = null;

    String? parsedBuyerName = json['buyer_name']?.toString() ??
        json['booked_by_name']?.toString() ??
        (json['booking'] is Map
            ? (json['booking']['buyer_name']?.toString() ??
                (json['booking']['buyer'] is Map ? json['booking']['buyer']['buyer_name']?.toString() : null) ??
                (json['booking']['buyer'] is Map ? json['booking']['buyer']['name']?.toString() : null))
            : null) ??
        (json['buyer'] is Map
            ? (json['buyer']['name']?.toString() ??
                json['buyer']['buyer_name']?.toString() ??
                json['buyer']['full_name']?.toString() ??
                ((json['buyer']['first_name']?.toString() ?? '') + ' ' + (json['buyer']['last_name']?.toString() ?? '')).trim())
            : null);
    if (parsedBuyerName != null && parsedBuyerName.trim().isEmpty) parsedBuyerName = null;

    final num? rRaw = json['rating'] is num
        ? json['rating']
        : (json['average_rating'] is num
            ? json['average_rating']
            : (double.tryParse(json['rating']?.toString() ?? json['average_rating']?.toString() ?? '')));

    return TradeModel(
      id: json['id']?.toString() ?? '',
      tradeCode: json['trade_code']?.toString() ?? 'TRD-GEN',
      title: json['title']?.toString() ?? 'Trade Lot',
      description: json['description']?.toString() ?? '',
      categoryId: json['category_id']?.toString(),
      farmerId: json['farmer_id']?.toString(),
      farmerName: parsedFarmerName,
      buyerName: parsedBuyerName,
      fpcId: json['fpc_id']?.toString(),
      fpcName: json['fpc_name']?.toString() ??
          (json['fpc'] is Map
              ? (json['fpc']['company_name']?.toString() ?? json['fpc']['name']?.toString() ?? json['fpc']['fpc_name']?.toString())
              : null),
      location: parsedLocation,
      lotIdentifier: json['lot_identifier']?.toString() ?? json['trade_code']?.toString() ?? '',
      productionType: json['production_type']?.toString() ?? 'Standard',
      breedOrVariety: json['breed_or_variety']?.toString() ?? 'Standard',
      feedType: json['feed_type']?.toString() ?? 'Natural',
      estimatedYieldRaw: json['estimated_yield'],
      quantityRaw: json['quantity'],
      unit: json['unit']?.toString() ?? 'quintal',
      durationDaysRaw: json['duration_days'],
      inputAdvanceRaw: json['input_advance'],
      estimatedMarketPriceRaw: json['estimated_market_price'],
      bookingPercentageRaw: json['booking_percentage'],
      totalSlotsRaw: json['total_slots'],
      bookedSlotsRaw: json['booked_slots'],
      bookingStartDate: json['booking_start_date']?.toString(),
      bookingEndDate: json['booking_end_date']?.toString(),
      productionStartDate: json['production_start_date']?.toString(),
      expectedSaleDate: json['expected_sale_date']?.toString(),
      tradeStatus: json['trade_status']?.toString() ?? 'OPEN',
      termsAndConditions: json['terms_and_conditions']?.toString(),
      ownershipDisclaimer: json['ownership_disclaimer']?.toString(),
      riskDisclaimer: json['risk_disclaimer']?.toString(),
      isActive: json['is_active'] == true || json['is_active']?.toString() == 'true',
      createdBy: json['created_by']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      rating: rRaw?.toDouble() ?? 0.0,
      coverImage: json['cover_image']?.toString(),
      thumbnail: json['thumbnail']?.toString(),
      images: parsedImages,
      documents: parsedDocuments,
      farmShedLocation: json['farm_shed_location']?.toString(),
      villageArea: json['village_area']?.toString(),
      district: json['district']?.toString(),
      state: json['state']?.toString(),
      pincode: json['pincode']?.toString(),
      currency: json['currency']?.toString(),
      vaccinationPlan: json['vaccination_plan']?.toString(),
      otherSpecifications: json['other_specifications']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) "id": id,
      "trade_code": tradeCode,
      "title": title,
      "description": description,
      if (categoryId != null) "category_id": categoryId,
      if (farmerId != null) "farmer_id": farmerId,
      if (farmerName != null) "farmer_name": farmerName,
      if (buyerName != null) "buyer_name": buyerName,
      if (fpcId != null) "fpc_id": fpcId,
      if (fpcName != null) "fpc_name": fpcName,
      if (location != null) "location": location,
      "lot_identifier": lotIdentifier,
      "production_type": productionType,
      "breed_or_variety": breedOrVariety,
      "feed_type": feedType,
      "estimated_yield": estimatedYield,
      "quantity": quantity,
      "unit": unit,
      "duration_days": durationDays,
      "input_advance": inputAdvance,
      "estimated_market_price": estimatedMarketPrice,
      "booking_percentage": bookingPercentageRaw ?? (bookingPercentage * 100),
      "total_slots": totalSlots,
      "booked_slots": bookedSlotsRaw ?? bookedSlots,
      if (bookingStartDate != null) "booking_start_date": bookingStartDate,
      if (bookingEndDate != null) "booking_end_date": bookingEndDate,
      if (productionStartDate != null) "production_start_date": productionStartDate,
      if (expectedSaleDate != null) "expected_sale_date": expectedSaleDate,
      "trade_status": tradeStatus,
      if (termsAndConditions != null) "terms_and_conditions": termsAndConditions,
      if (ownershipDisclaimer != null) "ownership_disclaimer": ownershipDisclaimer,
      if (riskDisclaimer != null) "risk_disclaimer": riskDisclaimer,
      "is_active": isActive,
      if (createdBy != null) "created_by": createdBy,
      if (createdAt != null) "created_at": createdAt,
      if (updatedAt != null) "updated_at": updatedAt,
      if (coverImage != null) "cover_image": coverImage,
      if (thumbnail != null) "thumbnail": thumbnail,
      "images": images,
      "documents": documents,
      if (farmShedLocation != null) "farm_shed_location": farmShedLocation,
      if (villageArea != null) "village_area": villageArea,
      if (district != null) "district": district,
      if (state != null) "state": state,
      if (pincode != null) "pincode": pincode,
      if (currency != null) "currency": currency,
      if (vaccinationPlan != null) "vaccination_plan": vaccinationPlan,
      if (otherSpecifications != null) "other_specifications": otherSpecifications,
    };
  }
}
