import 'package:flutter/material.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/widgets/app_network_image.dart';
import '../../trades/model/trade_model.dart';
import '../controller/explore_controller.dart';

class ExploreTradeCard extends StatelessWidget {
  final TradeModel trade;
  final ExploreController ctrl;

  const ExploreTradeCard({
    super.key,
    required this.trade,
    required this.ctrl,
  });

  @override
  Widget build(BuildContext context) {
    final risk = ctrl.riskLabel(trade);
    final riskColor = _riskColor(risk);
    final location = trade.location ?? trade.district ?? trade.state ?? '';
    final category = trade.productionType.isNotEmpty ? trade.productionType : '';

    return GestureDetector(
      onTap: () {
        AppRouter.push(AppRoutes.tradeDetail, extra: trade);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(color: Color(0x07000000), blurRadius: 8, offset: Offset(0, 2)),
          ],
          border: Border.all(color: const Color(0xFFF3F4F6)),
        ),
        child: Row(
          children: [
            // ── Left: Circular cover image or fallback icon ──
            _buildAvatar(riskColor),
            const SizedBox(width: 14),
            // ── Center: name + meta ──
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trade.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  if (location.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 12, color: Color(0xFF9CA3AF)),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            location,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      // Risk chip
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: riskColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          risk,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: riskColor,
                          ),
                        ),
                      ),
                      if (category.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            category,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // ── Right: price + chevron ──
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (trade.estimatedMarketPrice > 0)
                  Text(
                    '₹${trade.estimatedMarketPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF10B981),
                    ),
                  ),
                const SizedBox(height: 4),
                const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9CA3AF)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Circular cover image; fallback = coloured icon square
  Widget _buildAvatar(Color riskColor) {
    final hasCover = trade.coverImage != null && trade.coverImage!.isNotEmpty;

    if (hasCover) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          width: 44,
          height: 44,
          child: AppNetworkImage(
            url: trade.coverImage!,
            fit: BoxFit.cover,
            width: 44,
            height: 44,
            errorBuilder: (_, __, ___) => _fallbackIcon(riskColor),
          ),
        ),
      );
    }

    return _fallbackIcon(riskColor);
  }

  Widget _fallbackIcon(Color riskColor) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: riskColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Center(
        child: Icon(_tradeIcon(trade), size: 22, color: riskColor),
      ),
    );
  }

  Color _riskColor(String risk) {
    if (risk == 'High risk') return const Color(0xFFEF4444);
    if (risk == 'Medium risk') return const Color(0xFFF59E0B);
    return const Color(0xFF10B981);
  }

  IconData _tradeIcon(TradeModel t) {
    final type = t.productionType.toLowerCase();
    final title = t.title.toLowerCase();
    if (type.contains('poultry') || type.contains('broiler') || type.contains('chicken') || title.contains('chicken')) {
      return Icons.set_meal_outlined;
    } else if (type.contains('dairy') || type.contains('cow') || type.contains('milk') || title.contains('milk')) {
      return Icons.local_drink_outlined;
    } else if (type.contains('crop') || type.contains('wheat') || type.contains('rice') || title.contains('wheat')) {
      return Icons.grass_outlined;
    } else if (type.contains('fish') || type.contains('aqua') || title.contains('fish')) {
      return Icons.water_outlined;
    } else if (type.contains('goat') || type.contains('sheep') || title.contains('goat')) {
      return Icons.pets_outlined;
    } else if (title.contains('mango') || title.contains('fruit') || type.contains('fruit')) {
      return Icons.eco_outlined;
    }
    return Icons.agriculture_outlined;
  }
}
