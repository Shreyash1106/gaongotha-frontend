import 'package:flutter/material.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';
import '../model/fpc_model.dart';
import '../../trades/model/farmer_model.dart';
import 'write_review_screen.dart';

class FpcProfileScreen extends StatefulWidget {
  final FpcModel? fpc;
  final FarmerModel? farmer;

  const FpcProfileScreen({super.key, this.fpc, this.farmer});

  @override
  State<FpcProfileScreen> createState() => _FpcProfileScreenState();
}

class _FpcProfileScreenState extends State<FpcProfileScreen> {
  final NetworkService _networkService = NetworkService();
  bool _isLoading = true;
  Map<String, dynamic>? _fpcDetails;
  Map<String, dynamic>? _ratingsData;

  @override
  void initState() {
    super.initState();
    _fetchFpcProfileData();
  }

  Future<void> _fetchFpcProfileData() async {
    final fpcId = widget.fpc?.id ?? widget.farmer?.id ?? '029b6557-69de-4fc3-8aab-907857ed71db';
    try {
      dynamic detailsRes;
      try {
        detailsRes = await _networkService.getRequest(
          EndPoint.fpcDetailsUrl(fpcId),
          baseUrl: EndPoint.appBaseUrl,
        );
      } catch (_) {
        detailsRes = null;
      }

      if (detailsRes == null || (detailsRes is Map && (detailsRes.isEmpty || (detailsRes['data'] == null && detailsRes['id'] == null)))) {
        final listRes = await _networkService.getRequest(
          EndPoint.fpcsUrl,
          baseUrl: EndPoint.appBaseUrl,
        );

        List<dynamic> list = [];
        if (listRes is List) {
          list = listRes;
        } else if (listRes is Map && listRes['data'] is List) {
          list = listRes['data'] as List;
        }

        if (list.isNotEmpty) {
          final matched = list.firstWhere(
            (item) => item is Map && (item['id'] == fpcId || item['company_name'] == widget.fpc?.name),
            orElse: () => list.first,
          );
          if (matched is Map<String, dynamic>) {
            detailsRes = matched;
          }
        }
      }

      try {
        final ratingsRes = await _networkService.getRequest(
          EndPoint.fpcRatingsUrl(fpcId),
          baseUrl: EndPoint.appBaseUrl,
        );
        if (ratingsRes is Map<String, dynamic>) {
          _ratingsData = ratingsRes;
        }
      } catch (_) {}

      if (mounted) {
        setState(() {
          if (detailsRes is Map<String, dynamic>) {
            _fpcDetails = detailsRes['data'] is Map<String, dynamic>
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

  String _cleanAboutText(dynamic rawAbout, String companyName, String? contactPerson) {
    if (rawAbout == null) {
      return '$companyName is a Farmer Producer Company (FPC) operating in Maharashtra.${contactPerson != null && contactPerson.isNotEmpty ? ' Managed by $contactPerson, we' : ' We'} are committed to providing quality commodities and supporting our farmer partners.';
    }
    String str = rawAbout.toString().trim();
    if (str.startsWith('{description:') && str.endsWith('}')) {
      str = str.substring(13, str.length - 1).trim();
    } else if (str.startsWith('{') && str.endsWith('}')) {
      str = str.replaceAll(RegExp(r'^\{|\}$'), '').replaceAll(RegExp(r'^\w+:\s*'), '').trim();
    }
    return str.isNotEmpty
        ? str
        : '$companyName is a Farmer Producer Company (FPC) operating in Maharashtra. Managed by ${contactPerson ?? "our team"}, we are committed to providing quality commodities and supporting our farmer partners.';
  }

  void _navigateToWriteReview() {
    final bool isFarmerProfile = widget.farmer != null;
    final companyName = _fpcDetails?['company_name']?.toString() ??
        _fpcDetails?['basic_details']?['company_name']?.toString() ??
        _fpcDetails?['name']?.toString() ??
        widget.fpc?.name ??
        widget.farmer?.name ??
        (isFarmerProfile ? 'Farmer Partner' : 'FPC Partner');
    final officeAddr = _fpcDetails?['office_address']?.toString() ??
        _fpcDetails?['basic_details']?['office_address']?.toString() ??
        _fpcDetails?['address']?.toString();
    final opState = _fpcDetails?['operating_state']?.toString() ??
        _fpcDetails?['basic_details']?['operating_state']?.toString() ??
        _fpcDetails?['region']?.toString() ??
        widget.fpc?.region ??
        widget.farmer?.address;
    String region = [officeAddr, opState].where((s) => s != null && s.isNotEmpty).join(', ');
    if (region.isEmpty) region = 'Maharashtra';

    final profileImg = _fpcDetails?['profile_image']?.toString() ??
        _fpcDetails?['basic_details']?['profile_image']?.toString() ??
        widget.fpc?.profileImage;

    final tradesRaw = _fpcDetails?['past_work'] ??
        _fpcDetails?['trades'] ??
        _fpcDetails?['completed_trades'] ??
        _fpcDetails?['basic_details']?['past_work'] ??
        _fpcDetails?['basic_details']?['trades'];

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

    final realFpcId = widget.fpc?.id ??
        _fpcDetails?['basic_details']?['id']?.toString() ??
        _fpcDetails?['fpc_id']?.toString() ??
        _fpcDetails?['id']?.toString();

    final realFarmerId = widget.farmer?.id ??
        _fpcDetails?['basic_details']?['id']?.toString() ??
        _fpcDetails?['farmer_id']?.toString() ??
        _fpcDetails?['id']?.toString();

    final args = WriteReviewArgs(
      fpcId: isFarmerProfile ? null : realFpcId,
      farmerId: isFarmerProfile ? realFarmerId : null,
      name: companyName,
      profileImage: profileImg,
      location: region,
      memberSince: '2026',
      isFarmer: isFarmerProfile,
      tradeId: primaryTradeId,
      availableTrades: availableTrades,
    );

    AppRouter.push(AppRoutes.writeReview, extra: args);
  }

  @override
  Widget build(BuildContext context) {
    final fpc = widget.fpc;
    final farmer = widget.farmer;

    final companyName = _fpcDetails?['company_name']?.toString() ??
        _fpcDetails?['name']?.toString() ??
        fpc?.name ??
        farmer?.name ??
        'FPC Partner';

    final officeAddr = _fpcDetails?['office_address']?.toString() ?? _fpcDetails?['address']?.toString();
    final opState = _fpcDetails?['operating_state']?.toString() ?? _fpcDetails?['region']?.toString() ?? fpc?.region;

    String region = '';
    if (officeAddr != null && officeAddr.isNotEmpty && opState != null && opState.isNotEmpty) {
      region = '${officeAddr[0].toUpperCase()}${officeAddr.substring(1)}, $opState';
    } else if (opState != null && opState.isNotEmpty) {
      region = opState;
    } else if (officeAddr != null && officeAddr.isNotEmpty) {
      region = officeAddr;
    }

    num? parseNum(dynamic val) {
      if (val == null) return null;
      if (val is num) return val;
      return num.tryParse(val.toString());
    }

    final num? rawRating = parseNum(_ratingsData?['average_rating'] ?? _fpcDetails?['rating']) ?? (fpc?.rating != null ? parseNum(fpc!.rating) : null);
    final String avgRating = rawRating != null ? rawRating.toString() : '0';
    
    final num? rawReviews = parseNum(_ratingsData?['total_ratings'] ?? _fpcDetails?['review_count']) ?? (fpc?.reviewCount != null ? parseNum(fpc!.reviewCount) : null);
    final String totalRatings = rawReviews != null ? rawReviews.toString() : '0';

    final num? totalTradesNum = parseNum(_fpcDetails?['total_trades'] ?? _fpcDetails?['trades_count']) ?? (fpc?.totalTrades != null ? parseNum(fpc!.totalTrades) : null);
    final String tradesExecuted = totalTradesNum != null ? '$totalTradesNum' : '0';

    final num? buyersServedNum = parseNum(_fpcDetails?['buyers_served'] ?? _fpcDetails?['total_buyers']);
    final String buyersServed = buyersServedNum != null ? '$buyersServedNum' : '-';

    String activeSince = '-';
    final rawCreatedAt = _fpcDetails?['createdAt'] ?? _fpcDetails?['created_at'] ?? _fpcDetails?['active_since'];
    if (rawCreatedAt != null) {
      final dt = DateTime.tryParse(rawCreatedAt.toString());
      if (dt != null) {
        activeSince = '${dt.year}';
      } else {
        activeSince = rawCreatedAt.toString();
      }
    }

    final isVerified = _fpcDetails?['status']?.toString().toLowerCase() == 'active' ||
        _fpcDetails?['approval_status']?.toString().toLowerCase() == 'approved' ||
        fpc?.isVerified == true;

    // Categories list from API
    List<String> categories = [];
    final catRaw = _fpcDetails?['categories'];
    if (catRaw is List) {
      categories = catRaw.map((e) {
        if (e is Map) return e['name']?.toString() ?? e['category_name']?.toString() ?? '';
        return e?.toString() ?? '';
      }).where((s) => s.isNotEmpty).toList();
    } else if (fpc?.categories != null) {
      categories = fpc!.categories;
    }

    final String? profileImg = _fpcDetails?['profile_image']?.toString() ?? fpc?.profileImage;
    final String? contactPerson = _fpcDetails?['contact_person']?.toString() ?? fpc?.contactPerson;

    final initials = companyName.isNotEmpty
        ? companyName.trim().split(' ').length >= 2
            ? '${companyName.trim().split(' ')[0][0]}${companyName.trim().split(' ')[1][0]}'.toUpperCase()
            : companyName.substring(0, companyName.length >= 2 ? 2 : 1).toUpperCase()
        : 'FP';

    final aboutText = _cleanAboutText(
      _fpcDetails?['about'] ?? _fpcDetails?['description'],
      companyName,
      contactPerson,
    );

    // Farmer partners list from API
    final rawFarmersList = _fpcDetails?['farmer_partners'] ?? _fpcDetails?['farmers'];
    List<dynamic> apiFarmers = [];
    if (rawFarmersList is List) {
      apiFarmers = rawFarmersList;
    }

    // Past work list from API
    final rawTradesList = _fpcDetails?['trades'] ?? _fpcDetails?['past_work'];
    List<dynamic> apiTrades = [];
    if (rawTradesList is List) {
      apiTrades = rawTradesList;
    }

    // Reviews list from API
    final rawReviewsList = _ratingsData?['reviews'] ?? _fpcDetails?['reviews'] ?? _fpcDetails?['buyer_feedback'];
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
          'FPC',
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
                  // Header Info Section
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
                              companyName,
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
                                ...List.generate(5, (i) => const Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: Color(0xFFF59E0B),
                                )),
                                const SizedBox(width: 6),
                                Text(
                                  '$avgRating ($totalRatings reviews)',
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

                  // Category Tags Row
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (isVerified)
                        _badgeChip('Verified partner', const Color(0xFFD1FAE5), const Color(0xFF059669)),
                      ...categories.map((cat) => _tagChip(cat)),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Metrics Cards (3 columns)
                  Row(
                    children: [
                      Expanded(child: _metricCard(tradesExecuted, 'Trades executed')),
                      const SizedBox(width: 10),
                      Expanded(child: _metricCard(buyersServed, 'Buyers served')),
                      const SizedBox(width: 10),
                      Expanded(child: _metricCard(activeSince, 'Active since')),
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

                  const SizedBox(height: 16),

                  // Disclaimer Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFF3F4F6)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.home_outlined, size: 16, color: Color(0xFF9CA3AF)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '$companyName is an independent company, separate from Baap Experiences Pvt Ltd, engaged under a fixed-fee service agreement.',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280), height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Farmer Partners Section
                  const Text(
                    'Farmer partners',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                  ),
                  const SizedBox(height: 12),
                  if (apiFarmers.isNotEmpty)
                    ...apiFarmers.map((fItem) {
                      final fMap = fItem is Map ? fItem as Map<String, dynamic> : <String, dynamic>{};
                      final fName = fMap['name']?.toString() ?? fMap['first_name']?.toString() ?? 'Farmer';
                      final fInitials = fName.isNotEmpty ? fName.substring(0, fName.length >= 2 ? 2 : 1).toUpperCase() : 'FP';
                      final fRegion = fMap['address']?.toString() ?? fMap['region']?.toString() ?? 'India';
                      final fRating = parseNum(fMap['rating'])?.toDouble() ?? 0;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _farmerPartnerCard(fName, fInitials, fRegion, fRating),
                      );
                    })
                  else
                    const Text('No farmer partners listed yet.', style: TextStyle(fontSize: 13, color: Color(0xFF9CA3AF))),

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
                              final title = tradeItem['title']?.toString() ?? 'Batch';
                              final status = tradeItem['trade_status']?.toString() ?? tradeItem['status']?.toString() ?? 'Closed';
                              final num? tRating = parseNum(tradeItem['rating'] ?? tradeItem['average_rating']);

                              return Column(
                                children: [
                                  _pastWorkTile(title, status, rating: tRating?.toDouble()),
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

  Widget _farmerPartnerCard(String name, String initials, String region, double rating) {
    return GestureDetector(
      onTap: () {
        final farmerModel = FarmerModel(
          id: name.hashCode.toString(),
          userId: name.hashCode.toString(),
          name: name,
          address: region,
          farmType: 'Poultry',
        );
        AppRouter.push(AppRoutes.farmerProfile, extra: farmerModel);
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
                initials,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$region · ★$rating',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }

  Widget _pastWorkTile(String title, String status, {double? rating}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                ),
                if (rating != null && rating > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    '★ ${rating.toStringAsFixed(1)}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFD97706)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            status,
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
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
