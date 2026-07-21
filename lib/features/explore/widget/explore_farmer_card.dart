import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/networks/end_point.dart';
import '../../../../utils/networks/network_service.dart';
import '../../trades/controller/trades_controller.dart';
import '../../trades/model/farmer_model.dart';

class ExploreFarmerCard extends StatefulWidget {
  final FarmerModel farmer;
  const ExploreFarmerCard({super.key, required this.farmer});

  @override
  State<ExploreFarmerCard> createState() => _ExploreFarmerCardState();
}

class _ExploreFarmerCardState extends State<ExploreFarmerCard> {
  static final Map<String, Map<String, dynamic>> _ratingCache = {};

  double _rating = 0.0;
  int _reviews = 0;

  @override
  void initState() {
    super.initState();
    _loadRatingData();
  }

  @override
  void didUpdateWidget(covariant ExploreFarmerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.farmer.id != widget.farmer.id ||
        oldWidget.farmer.rating != widget.farmer.rating) {
      _loadRatingData();
    }
  }

  void _loadRatingData() {
    _rating = widget.farmer.rating;
    _reviews = widget.farmer.reviewCount;

    final farmerId = widget.farmer.id;

    if (_rating > 0.0) {
      if (farmerId.isNotEmpty) {
        _ratingCache[farmerId] = {'rating': _rating, 'reviews': _reviews};
      }
      return;
    }

    if (farmerId.isNotEmpty && _ratingCache.containsKey(farmerId)) {
      _rating = _ratingCache[farmerId]!['rating'] as double;
      _reviews = _ratingCache[farmerId]!['reviews'] as int;
      return;
    }

    // Attempt fallback from loaded trades
    if (Get.isRegistered<TradesController>()) {
      final tradesCtrl = Get.find<TradesController>();
      final matchingTrades = tradesCtrl.allTrades.where((t) =>
        (t.farmerId != null && (t.farmerId == widget.farmer.id || t.farmerId == widget.farmer.userId)) ||
        (t.farmerName != null && widget.farmer.name.isNotEmpty && t.farmerName!.toLowerCase().contains(widget.farmer.name.toLowerCase()))
      ).toList();

      final ratedTrades = matchingTrades.where((t) => t.rating > 0).toList();
      if (ratedTrades.isNotEmpty) {
        final sum = ratedTrades.fold<double>(0.0, (acc, t) => acc + t.rating);
        _rating = double.parse((sum / ratedTrades.length).toStringAsFixed(1));
        _reviews = ratedTrades.length;
        _ratingCache[farmerId] = {'rating': _rating, 'reviews': _reviews};
        return;
      }
    }

    // Fetch from details API if still 0
    _fetchDetailsRating(farmerId);
  }

  Future<void> _fetchDetailsRating(String farmerId) async {
    if (farmerId.isEmpty || _ratingCache.containsKey(farmerId)) return;
    try {
      final net = NetworkService();
      final res = await net.getRequest(
        EndPoint.farmerDetailsUrl(farmerId),
        baseUrl: EndPoint.appBaseUrl,
      );

      if (res is Map<String, dynamic>) {
        final details = res['data'] is Map<String, dynamic>
            ? res['data'] as Map<String, dynamic>
            : res;

        num? parseNum(dynamic val) {
          if (val == null) return null;
          if (val is num) return val;
          return num.tryParse(val.toString());
        }

        final tradesRaw = details['trades'];
        List<dynamic> apiTrades = tradesRaw is List ? tradesRaw : [];

        num? rawR = parseNum(details['rating'] ?? details['average_rating']);
        num? rawRev = parseNum(details['review_count'] ?? details['total_ratings'] ?? details['reviews']);

        double compR = rawR?.toDouble() ?? 0.0;
        int compRev = rawRev?.toInt() ?? 0;

        if (compR == 0.0 && apiTrades.isNotEmpty) {
          List<double> found = [];
          for (var t in apiTrades) {
            if (t is Map) {
              final num? trR = parseNum(t['rating'] ?? t['average_rating'] ?? (t['fpc'] is Map ? t['fpc']['rating'] : null));
              if (trR != null && trR > 0) {
                found.add(trR.toDouble());
              }
            }
          }
          if (found.isNotEmpty) {
            final sum = found.reduce((a, b) => a + b);
            compR = double.parse((sum / found.length).toStringAsFixed(1));
            if (compRev == 0) compRev = found.length;
          }
        }

        if (compR > 0 || compRev > 0) {
          _ratingCache[farmerId] = {'rating': compR, 'reviews': compRev};
          if (mounted) {
            setState(() {
              _rating = compR;
              _reviews = compRev;
            });
          }
        }
      }
    } catch (_) {}
  }

  String get _initials {
    final parts = widget.farmer.name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (widget.farmer.name.isNotEmpty) {
      return widget.farmer.name.substring(0, widget.farmer.name.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'FP';
  }

  Color _avatarColor() {
    final colors = [
      const Color(0xFF10B981),
      const Color(0xFF6366F1),
      const Color(0xFFF59E0B),
      const Color(0xFFEC4899),
      const Color(0xFF0EA5E9),
      const Color(0xFF84CC16),
    ];
    return colors[widget.farmer.name.hashCode.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final location = widget.farmer.address ?? '';
    final farmType = widget.farmer.farmType ?? '';
    final tagColor = _avatarColor();
    final profileImg = widget.farmer.profileImage;

    return GestureDetector(
      onTap: () => AppRouter.push(AppRoutes.farmerProfile, extra: widget.farmer),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Color(0x07000000), blurRadius: 8, offset: Offset(0, 2)),
          ],
          border: Border.all(color: const Color(0xFFF3F4F6)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar (Network Image if present, else initials)
            if (profileImg != null && profileImg.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(23),
                child: Image.network(
                  profileImg,
                  width: 46,
                  height: 46,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildAvatarBox(tagColor),
                ),
              )
            else
              _buildAvatarBox(tagColor),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.farmer.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9CA3AF)),
                    ],
                  ),
                  if (location.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      location,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 6),
                  // Rating Stars row
                  Row(
                    children: [
                      ...List.generate(5, (i) {
                        if (i < _rating.floor()) {
                          return const Icon(Icons.star_rounded, size: 13, color: Color(0xFFF59E0B));
                        } else if (i < _rating) {
                          return const Icon(Icons.star_half_rounded, size: 13, color: Color(0xFFF59E0B));
                        }
                        return const Icon(Icons.star_outline_rounded, size: 13, color: Color(0xFFD1D5DB));
                      }),
                      const SizedBox(width: 4),
                      Text(
                        _rating > 0 ? _rating.toStringAsFixed(1) : '0',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF374151), fontWeight: FontWeight.w600),
                      ),
                      Text(
                        _reviews > 0 ? ' ($_reviews reviews)' : ' (0 reviews)',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                      ),
                    ],
                  ),
                  if (farmType.isNotEmpty || widget.farmer.isVerified) ...[
                    const SizedBox(height: 8),
                    // Tags
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (farmType.isNotEmpty)
                          _chip(farmType, const Color(0xFFF3F4F6), const Color(0xFF374151)),
                        if (widget.farmer.isVerified)
                          _chip('Verified', const Color(0xFFD1FAE5), const Color(0xFF059669)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarBox(Color tagColor) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: tagColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: tagColor.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Center(
        child: Text(
          _initials,
          style: TextStyle(
            color: tagColor,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, Color bg, Color text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: text)),
    );
  }
}
