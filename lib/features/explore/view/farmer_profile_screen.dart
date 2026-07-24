import 'package:flutter/material.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';
import '../../trades/model/farmer_model.dart';
import '../model/fpc_model.dart';

import 'write_review_screen.dart';

class FarmerProfileScreen extends StatefulWidget {
  final FarmerModel? farmer;

  const FarmerProfileScreen({super.key, this.farmer});

  @override
  State<FarmerProfileScreen> createState() => _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends State<FarmerProfileScreen> {
  final NetworkService _networkService = NetworkService();
  bool _isLoading = true;
  Map<String, dynamic>? _farmerDetails;

  @override
  void initState() {
    super.initState();
    _fetchFarmerProfileData();
  }

  Future<void> _fetchFarmerProfileData() async {
    final farmerId = widget.farmer?.id ?? '3871b5fb-c5c0-4ae8-ab40-91300545ac1b';
    try {
      final detailsRes = await _networkService.getRequest(
        EndPoint.farmerDetailsUrl(farmerId),
        baseUrl: EndPoint.appBaseUrl,
      );

      if (mounted) {
        setState(() {
          if (detailsRes is Map<String, dynamic>) {
            _farmerDetails = detailsRes['data'] is Map<String, dynamic>
                ? detailsRes['data'] as Map<String, dynamic>
                : detailsRes;
          }
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToWriteReview() {
    final firstName = _farmerDetails?['first_name']?.toString() ??
        _farmerDetails?['basic_details']?['first_name']?.toString() ??
        '';
    final lastName = _farmerDetails?['last_name']?.toString() ??
        _farmerDetails?['basic_details']?['last_name']?.toString() ??
        '';
    final name = (firstName.isNotEmpty || lastName.isNotEmpty)
        ? '$firstName $lastName'.trim()
        : (_farmerDetails?['name']?.toString() ?? widget.farmer?.name ?? 'Farmer Partner');
    final region = _farmerDetails?['address']?.toString() ??
        _farmerDetails?['basic_details']?['address']?.toString() ??
        widget.farmer?.address ??
        'Sangli, Maharashtra';
    final userObj = _farmerDetails?['user'] is Map ? _farmerDetails!['user'] as Map : null;
    final String? profileImg = userObj?['profile_image']?.toString() ??
        _farmerDetails?['profile_image']?.toString() ??
        _farmerDetails?['basic_details']?['profile_image']?.toString();

    final tradesRaw = _farmerDetails?['past_work'] ??
        _farmerDetails?['trades'] ??
        _farmerDetails?['completed_trades'] ??
        _farmerDetails?['basic_details']?['past_work'] ??
        _farmerDetails?['basic_details']?['trades'];

    List<Map<String, dynamic>> availableTrades = [];
    String? primaryTradeId;

    if (tradesRaw is List && tradesRaw.isNotEmpty) {
      for (var t in tradesRaw) {
        if (t is Map) {
          final tId = t['trade_id'] ?? t['id'] ?? t['trade']?['id'] ?? t['_id'];
          if (tId != null && tId.toString().isNotEmpty) {
            final title = t['trade_title'] ??
                t['title'] ??
                t['trade_code'] ??
                t['crop_type'] ??
                t['commodity'] ??
                t['trade']?['title'] ??
                'Trade';
            availableTrades.add({
              'id': tId.toString(),
              'title': title.toString(),
            });
          }
        }
      }
      if (availableTrades.isNotEmpty) {
        primaryTradeId = availableTrades.first['id']?.toString();
      }
    }

    final realFarmerId = widget.farmer?.id ??
        _farmerDetails?['basic_details']?['id']?.toString() ??
        _farmerDetails?['farmer_id']?.toString() ??
        _farmerDetails?['id']?.toString();

    final args = WriteReviewArgs(
      farmerId: realFarmerId,
      name: name,
      profileImage: profileImg,
      location: region,
      memberSince: _farmerDetails?['partnered_since']?.toString() ?? 'Aug 2022',
      isFarmer: true,
      tradeId: primaryTradeId,
      availableTrades: availableTrades,
    );

    AppRouter.push(AppRoutes.writeReview, extra: args);
  }

  @override
  Widget build(BuildContext context) {
    final farmer = widget.farmer;

    final firstName = _farmerDetails?['first_name']?.toString() ?? '';
    final lastName = _farmerDetails?['last_name']?.toString() ?? '';
    final name = (firstName.isNotEmpty || lastName.isNotEmpty)
        ? '$firstName $lastName'.trim()
        : (farmer?.name ?? 'Farmer Partner');

    final region = _farmerDetails?['address']?.toString() ?? farmer?.address ?? '';

    final userObj = _farmerDetails?['user'] is Map ? _farmerDetails!['user'] as Map : null;
    final String? profileImg = userObj?['profile_image']?.toString() ?? _farmerDetails?['profile_image']?.toString();

    num? parseNum(dynamic val) {
      if (val == null) return null;
      if (val is num) return val;
      return num.tryParse(val.toString());
    }

    // Metrics from API
    final tradesRaw = _farmerDetails?['trades'];
    List<dynamic> apiTrades = [];
    if (tradesRaw is List) {
      apiTrades = tradesRaw;
    }

    // Rating & reviews from API
    final num? rawRating = parseNum(_farmerDetails?['rating'] ?? _farmerDetails?['average_rating']) ?? (farmer?.rating != null ? parseNum(farmer!.rating) : null);
    final num? rawReviews = parseNum(_farmerDetails?['review_count'] ?? _farmerDetails?['total_ratings'] ?? _farmerDetails?['reviews']) ?? (farmer?.reviewCount != null ? parseNum(farmer!.reviewCount) : null);

    double computedRating = rawRating?.toDouble() ?? 0.0;
    int computedReviews = rawReviews?.toInt() ?? 0;

    if (computedRating == 0.0 && apiTrades.isNotEmpty) {
      List<double> foundRatings = [];
      for (var t in apiTrades) {
        if (t is Map) {
          final num? trRating = parseNum(t['rating'] ?? t['average_rating'] ?? (t['fpc'] is Map ? t['fpc']['rating'] : null));
          if (trRating != null && trRating > 0) {
            foundRatings.add(trRating.toDouble());
          }
        }
      }
      if (foundRatings.isNotEmpty) {
        final sum = foundRatings.reduce((a, b) => a + b);
        computedRating = double.parse((sum / foundRatings.length).toStringAsFixed(1));
        if (computedReviews == 0) {
          computedReviews = foundRatings.length;
        }
      }
    }

    final String ratingStr = computedRating > 0 ? computedRating.toStringAsFixed(1) : '0';
    final String reviewStr = computedReviews > 0 ? computedReviews.toString() : '0';

    final num totalBatchesNum = parseNum(_farmerDetails?['total_batches']) ?? apiTrades.length;
    final String totalBatches = '$totalBatchesNum';

    final num? expNum = parseNum(_farmerDetails?['experience_years']);
    final String expYears = expNum != null ? '$expNum yrs' : '-';

    String partneredSince = '-';
    if (_farmerDetails?['partnered_since'] != null) {
      partneredSince = _farmerDetails!['partnered_since'].toString();
    } else if (_farmerDetails?['created_at'] != null) {
      final dt = DateTime.tryParse(_farmerDetails!['created_at'].toString());
      if (dt != null) partneredSince = '${dt.year}';
    }

    // Status & Badges
    final isVerified = _farmerDetails?['status']?.toString().toLowerCase() == 'active' ||
        userObj?['is_verified'] == true ||
        _farmerDetails?['approval_status']?.toString().toLowerCase() == 'approved';

    final farmType = _farmerDetails?['farm_type']?.toString() ?? farmer?.farmType;

    // FPC Info from Trades
    Map<String, dynamic>? firstFpc;
    for (var t in apiTrades) {
      if (t is Map && t['fpc'] is Map) {
        firstFpc = t['fpc'] as Map<String, dynamic>;
        break;
      }
    }

    final fpcName = firstFpc?['company_name']?.toString();
    final fpcOffice = firstFpc?['office_address']?.toString() ?? '';
    final fpcState = firstFpc?['operating_state']?.toString() ?? '';
    final fpcRegionStr = [fpcOffice, fpcState].where((s) => s.isNotEmpty).join(', ');
    final fpcId = firstFpc?['id']?.toString();
    final fpcRating = firstFpc?['rating']?.toString() ?? '0';

    final initials = name.isNotEmpty
        ? name.trim().split(' ').length >= 2
            ? '${name.trim().split(' ')[0][0]}${name.trim().split(' ')[1][0]}'.toUpperCase()
            : name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase()
        : 'FP';

    // About text from API
    String aboutText = _farmerDetails?['about']?.toString() ?? _farmerDetails?['farm_details']?.toString() ?? '';
    if (aboutText.isEmpty) {
      final fpcMention = fpcName != null ? ' Partnered with $fpcName since $partneredSince.' : '';
      aboutText = '$name is a ${farmType ?? 'poultry'} farmer operating in ${region.isNotEmpty ? region : 'India'}.$fpcMention Active across $totalBatches batches.';
    }

    // Reviews list from API
    final rawReviewsList = _farmerDetails?['reviews'] ?? _farmerDetails?['buyer_feedback'];
    List<dynamic> apiReviews = [];
    if (rawReviewsList is List) {
      apiReviews = rawReviewsList;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: Color(0xFF1F2937)),
          onPressed: () => AppRouter.pop(),
        ),
        title: const Text(
          'Farmer partner',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz_rounded, size: 24, color: Color(0xFF1F2937)),
            onPressed: () {},
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF059669)))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Header Info
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (profileImg != null && profileImg.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(34),
                          child: Image.network(
                            profileImg,
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => CircleAvatar(
                              radius: 34,
                              backgroundColor: const Color(0xFFD1FAE5),
                              child: Text(
                                initials,
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF059669)),
                              ),
                            ),
                          ),
                        )
                      else
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: const Color(0xFFD1FAE5),
                          child: Text(
                            initials,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF059669)),
                          ),
                        ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF111827),
                                letterSpacing: -0.3,
                              ),
                            ),
                            if (region.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                region,
                                style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
                              ),
                            ],
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                 ...List.generate(5, (i) {
                                   final double r = computedRating;
                                   if (i < r.floor()) {
                                     return const Icon(Icons.star_rounded, size: 16, color: Color(0xFFF59E0B));
                                   } else if (i < r) {
                                     return const Icon(Icons.star_half_rounded, size: 16, color: Color(0xFFF59E0B));
                                   }
                                   return const Icon(Icons.star_outline_rounded, size: 16, color: Color(0xFFD1D5DB));
                                 }),
                                 const SizedBox(width: 6),
                                 Text(
                                   '$ratingStr ($reviewStr reviews)',
                                   style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
                                 ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Badges Row
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (isVerified)
                        _badgeChip('Verified farmer', const Color(0xFFD1FAE5), const Color(0xFF059669)),
                      if (farmType != null && farmType.isNotEmpty)
                        _tagChip(farmType),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Metrics Cards (3 columns)
                  Row(
                    children: [
                      Expanded(child: _metricCard(totalBatches, 'Batches reared')),
                      const SizedBox(width: 10),
                      Expanded(child: _metricCard(expYears, 'Experience')),
                      const SizedBox(width: 10),
                      Expanded(child: _metricCard(partneredSince, 'Partnered since')),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // About Section
                  const Text(
                    'About',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    aboutText,
                    style: const TextStyle(fontSize: 13.5, color: Color(0xFF4B5563), height: 1.5, fontWeight: FontWeight.w400),
                  ),

                  if (fpcName != null && fpcName.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    // Executes for Section
                    const Text(
                      'Executes for',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () {
                        if (fpcId != null) {
                          final fpcModel = FpcModel(
                            id: fpcId,
                            name: fpcName,
                            region: fpcRegionStr,
                            totalTrades: 0,
                            rating: double.tryParse(fpcRating) ?? 0,
                            reviewCount: 0,
                            categories: [],
                            isVerified: true,
                          );
                          AppRouter.push(AppRoutes.fpcProfile, extra: fpcModel);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: const Color(0xFFD1FAE5),
                              child: Text(
                                fpcName.isNotEmpty ? fpcName.substring(0, fpcName.length >= 2 ? 2 : 1).toUpperCase() : 'FP',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    fpcName,
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$fpcRegionStr · ★$fpcRating',
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9CA3AF)),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Past Work Section
                  const Text(
                    'Past work',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Column(
                      children: apiTrades.isNotEmpty
                          ? apiTrades.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final tradeItem = entry.value as Map<String, dynamic>;
                              final title = tradeItem['title']?.toString() ?? 'Batch trade';
                              final statusStr = tradeItem['trade_status']?.toString() ?? 'OPEN';
                              final isOpen = statusStr.toUpperCase() == 'OPEN';
                              final displayStatus = isOpen ? 'In progress' : 'Closed · ★5.0';

                              return Column(
                                children: [
                                  _pastWorkTile('Batch #${apiTrades.length - idx} — $title', displayStatus, isInProgress: isOpen),
                                  if (idx < apiTrades.length - 1)
                                    const Divider(height: 1, color: Color(0xFFF3F4F6)),
                                ],
                              );
                            }).toList()
                          : [
                              const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text('No past work recorded yet.', style: TextStyle(fontSize: 13, color: Color(0xFF9CA3AF))),
                              ),
                            ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Buyer Feedback Section
                  const Text(
                    'Buyer feedback',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                  ),
                  const SizedBox(height: 14),
                  if (apiReviews.isNotEmpty)
                    ...apiReviews.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final rev = entry.value as Map<String, dynamic>;
                      final rName = rev['author_name']?.toString() ?? rev['user_name']?.toString() ?? 'Buyer';
                      final rInitials = rName.isNotEmpty ? rName.substring(0, rName.length >= 2 ? 2 : 1).toUpperCase() : 'B';
                      final rDate = rev['created_at']?.toString() ?? '';
                      final rComment = rev['comment']?.toString() ?? rev['review']?.toString() ?? '';

                      return Column(
                        children: [
                          _feedbackItem(
                            name: rName,
                            initials: rInitials,
                            date: rDate,
                            comment: rComment,
                          ),
                          if (idx < apiReviews.length - 1)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Divider(height: 1, color: Color(0xFFE5E7EB)),
                            ),
                        ],
                      );
                    })
                  else
                    const Text('No buyer feedback yet.', style: TextStyle(fontSize: 13, color: Color(0xFF9CA3AF))),

                  const SizedBox(height: 32),

                  // Write a review button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFD1D5DB)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _navigateToWriteReview,
                      child: const Text(
                        'Write a review',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _badgeChip(String label, Color bg, Color text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: text),
      ),
    );
  }

  Widget _tagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
      ),
    );
  }

  Widget _metricCard(String val, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            val,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _pastWorkTile(String title, String status, {bool isInProgress = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isInProgress ? FontWeight.w700 : FontWeight.w500,
              color: isInProgress ? const Color(0xFF059669) : const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _feedbackItem({
    required String name,
    required String initials,
    required String date,
    required String comment,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: const Color(0xFFD1FAE5),
          child: Text(
            initials,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                  ),
                  const Spacer(),
                  Text(
                    date,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: List.generate(5, (_) => const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF59E0B))),
              ),
              const SizedBox(height: 6),
              Text(
                comment,
                style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563), height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
