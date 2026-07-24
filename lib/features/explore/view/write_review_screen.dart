import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';

class WriteReviewArgs {
  final String? farmerId;
  final String? fpcId;
  final String name;
  final String? profileImage;
  final String? location;
  final String? memberSince;
  final bool isFarmer;
  final String? tradeId;
  final String? tradeTitle;
  final String? completedDate;
  final List<Map<String, dynamic>>? availableTrades;

  WriteReviewArgs({
    this.farmerId,
    this.fpcId,
    required this.name,
    this.profileImage,
    this.location,
    this.memberSince,
    this.isFarmer = true,
    this.tradeId,
    this.tradeTitle,
    this.completedDate,
    this.availableTrades,
  });
}

class WriteReviewScreen extends StatefulWidget {
  final WriteReviewArgs? args;

  const WriteReviewScreen({super.key, this.args});

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  final NetworkService _networkService = NetworkService();
  final TextEditingController _reviewController = TextEditingController();
  int _rating = 4;
  bool _isSubmitting = false;

  late String _selectedTradeId;

  @override
  void initState() {
    super.initState();
    final args = widget.args;
    final trades = args?.availableTrades ?? [];

    if (args?.tradeId != null && args!.tradeId!.isNotEmpty) {
      _selectedTradeId = args.tradeId!;
    } else if (trades.isNotEmpty && trades[0]['id'] != null) {
      _selectedTradeId = trades[0]['id'].toString();
    } else {
      _selectedTradeId = '';
    }

    _reviewController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  String get _ratingLabel {
    switch (_rating) {
      case 1:
        return 'Poor';
      case 2:
        return 'Fair';
      case 3:
        return 'Average';
      case 4:
        return 'Good';
      case 5:
        return 'Excellent';
      default:
        return 'Good';
    }
  }

  Future<void> _submitReview() async {
    final args = widget.args;
    final isFarmer = args?.isFarmer ?? true;
    final reviewText = _reviewController.text.trim();

    if (_selectedTradeId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No valid completed trade selected. A valid trade is required to submit a review.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final endpoint = isFarmer ? EndPoint.postFarmerRatingUrl : EndPoint.postFpcRatingUrl;
      final payload = {
        'trade_id': _selectedTradeId,
        'rating': _rating,
        'review': reviewText.isNotEmpty ? reviewText : 'Very professional and smooth transaction!',
      };

      await _networkService.postRequest(
        endpoint,
        baseUrl: EndPoint.appBaseUrl,
        body: payload,
      );

      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Review submitted successfully!'),
            backgroundColor: Color(0xFF059669),
          ),
        );
        AppRouter.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        String errMessage = 'Failed to submit review';
        if (e is DioException) {
          final resData = e.response?.data;
          if (resData is Map) {
            errMessage = resData['message']?.toString() ?? resData['error']?.toString() ?? resData.toString();
          } else if (resData != null) {
            errMessage = resData.toString();
          } else {
            errMessage = e.message ?? e.toString();
          }
        } else {
          errMessage = e.toString();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errMessage),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = widget.args;
    final name = args?.name ?? 'Partner';
    final profileImg = args?.profileImage;
    final location = args?.location ?? 'Maharashtra';
    final memberSince = args?.memberSince ?? '2026';
    final isFarmer = args?.isFarmer ?? true;
    final completedDate = args?.completedDate ?? '20 Jul 2026';
    final trades = args?.availableTrades ?? [];

    final rawTradeId = _selectedTradeId;
    final tradeIdShort = rawTradeId.length > 8 ? rawTradeId.substring(0, 8).toUpperCase() : rawTradeId.toUpperCase();
    final tradeIdStr = rawTradeId.isNotEmpty ? 'TRD-$tradeIdShort' : 'N/A';

    final initials = name.trim().split(' ').length >= 2
        ? '${name.trim().split(' ')[0][0]}${name.trim().split(' ')[1][0]}'.toUpperCase()
        : (name.length >= 2 ? name.substring(0, 2).toUpperCase() : name.toUpperCase());

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF111827)),
          onPressed: () => AppRouter.pop(),
        ),
        title: const Text(
          'Write a Review',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Card: Partner & Trade Info Split
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    boxShadow: const [
                      BoxShadow(color: Color(0x06000000), blurRadius: 10, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Side: Partner Info
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (profileImg != null && profileImg.isNotEmpty)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(28),
                                    child: Image.network(
                                      profileImg,
                                      width: 56,
                                      height: 56,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => _avatarFallback(initials),
                                    ),
                                  )
                                else
                                  _avatarFallback(initials),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              name,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.check_circle, size: 12, color: Color(0xFF059669)),
                                  const SizedBox(width: 4),
                                  Text(
                                    isFarmer ? 'Verified Farmer' : 'Verified FPC',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF059669)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.location_on_outlined, size: 13, color: Color(0xFF6B7280)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'District: $location',
                                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF4B5563)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF6B7280)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    'Member since $memberSince',
                                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF4B5563)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Vertical Divider
                      Container(
                        width: 1,
                        height: 130,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        color: const Color(0xFFE5E7EB),
                      ),

                      // Right Side: Trade Details
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Trade Details',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Trade ID',
                              style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                            ),
                            const SizedBox(height: 2),

                            // If multiple trades available, render dropdown selector
                            if (trades.length > 1)
                              DropdownButton<String>(
                                value: _selectedTradeId,
                                isExpanded: true,
                                underline: const SizedBox(),
                                icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF059669)),
                                items: trades.map((t) {
                                  final id = t['id']?.toString() ?? '';
                                  final short = id.length > 8 ? id.substring(0, 8).toUpperCase() : id.toUpperCase();
                                  return DropdownMenuItem<String>(
                                    value: id,
                                    child: Text(
                                      'TRD-$short',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF059669)),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (newVal) {
                                  if (newVal != null) {
                                    setState(() {
                                      _selectedTradeId = newVal;
                                    });
                                  }
                                },
                              )
                            else
                              Text(
                                tradeIdStr,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF059669)),
                              ),

                            const SizedBox(height: 10),
                            const Text(
                              'Completed on',
                              style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              completedDate,
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Trade Completed Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(
                          color: Color(0xFF059669),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, size: 18, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Trade Completed',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF065F46)),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              isFarmer
                                  ? 'You can now write a review for this farmer'
                                  : 'You can now write a review for this FPC',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF047857)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Main Form Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    boxShadow: const [
                      BoxShadow(color: Color(0x06000000), blurRadius: 10, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Rating Section
                      Row(
                        children: const [
                          Text(
                            'Your Rating ',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
                          ),
                          Text(
                            '*',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Interactive Stars
                      Row(
                        children: List.generate(5, (index) {
                          final starNum = index + 1;
                          final isSelected = starNum <= _rating;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _rating = starNum;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Icon(
                                isSelected ? Icons.star_rounded : Icons.star_outline_rounded,
                                size: 36,
                                color: isSelected ? const Color(0xFFF59E0B) : const Color(0xFFD1D5DB),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _ratingLabel,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF059669)),
                      ),

                      const SizedBox(height: 20),

                      // Review Text Input Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Flexible(
                            child: Text(
                              'Your Review (Optional)',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${_reviewController.text.length}/500',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      TextField(
                        controller: _reviewController,
                        maxLength: 500,
                        maxLines: 4,
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'Very professional and smooth transaction!',
                          hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13.5),
                          contentPadding: const EdgeInsets.all(14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF059669), width: 1.5),
                          ),
                          fillColor: const Color(0xFFFAFAFA),
                          filled: true,
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Thank You Banner
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFF3F4F6)),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.volunteer_activism_outlined, size: 18, color: Color(0xFF059669)),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Thank you! Your feedback helps other buyers make informed decisions.',
                                style: TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF059669),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          onPressed: _isSubmitting ? null : _submitReview,
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Submit Review',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Public Warning Note Footer
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.lock_outline_rounded, size: 14, color: Color(0xFF9CA3AF)),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Your review will be public and visible to other buyers.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatarFallback(String initials) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFFCE7F3),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFF472B6), width: 1.5),
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFFDB2777)),
        ),
      ),
    );
  }
}
