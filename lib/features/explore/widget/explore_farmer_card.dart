import 'package:flutter/material.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../trades/model/farmer_model.dart';

class ExploreFarmerCard extends StatelessWidget {
  final FarmerModel farmer;
  const ExploreFarmerCard({super.key, required this.farmer});

  String get _initials {
    final parts = farmer.name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (farmer.name.isNotEmpty) {
      return farmer.name.substring(0, farmer.name.length >= 2 ? 2 : 1).toUpperCase();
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
    return colors[farmer.name.hashCode.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final location = farmer.address ?? '';
    final farmType = farmer.farmType ?? '';
    final tagColor = _avatarColor();
    final profileImg = farmer.profileImage;

    return GestureDetector(
      onTap: () => AppRouter.push(AppRoutes.farmerProfile, extra: farmer),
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
                          farmer.name,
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
                  // Rating Stars row (render only if rating/reviews exist)
                  Row(
                    children: [
                      ...List.generate(5, (i) {
                        if (i < farmer.rating.floor()) {
                          return const Icon(Icons.star_rounded, size: 13, color: Color(0xFFF59E0B));
                        } else if (i < farmer.rating) {
                          return const Icon(Icons.star_half_rounded, size: 13, color: Color(0xFFF59E0B));
                        }
                        return const Icon(Icons.star_outline_rounded, size: 13, color: Color(0xFFD1D5DB));
                      }),
                      const SizedBox(width: 4),
                      Text(
                        farmer.rating > 0 ? farmer.rating.toStringAsFixed(1) : '0',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF374151), fontWeight: FontWeight.w600),
                      ),
                      Text(
                        farmer.reviewCount > 0 ? ' (${farmer.reviewCount} reviews)' : ' (0 reviews)',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                      ),
                    ],
                  ),
                  if (farmType.isNotEmpty || farmer.isVerified) ...[
                    const SizedBox(height: 8),
                    // Tags
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (farmType.isNotEmpty)
                          _chip(farmType, const Color(0xFFF3F4F6), const Color(0xFF374151)),
                        if (farmer.isVerified)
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
