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

    // Duration: durationDays → months (round off)
    final durationMonths = trade.durationDays > 0
        ? (trade.durationDays / 30).round()
        : 0;
    final durationText = durationMonths > 0 ? '$durationMonths mo' : '';

    return GestureDetector(
      onTap: () => AppRouter.push(AppRoutes.tradeDetail, extra: trade),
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
            // ── Left: Cover image (rounded square) ──
            _buildLeadingImage(riskColor),
            const SizedBox(width: 14),

            // ── Center: name + location ──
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
                  const SizedBox(height: 4),
                  if (location.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 13, color: Color(0xFF9CA3AF)),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            location,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // ── Right: price + duration ──
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (trade.estimatedMarketPrice > 0)
                  Text(
                    '₹${_formatPrice(trade.estimatedMarketPrice)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF10B981),
                    ),
                  ),
                if (durationText.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    durationText,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Shows cover_image (rounded square) if available; else shows icon placeholder.
  Widget _buildLeadingImage(Color riskColor) {
    final coverUrl = trade.coverImage;
    final hasImage = coverUrl != null && coverUrl.trim().isNotEmpty && coverUrl != 'null';

    if (hasImage) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AppNetworkImage(
          url: coverUrl,
          width: 52,
          height: 52,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _iconPlaceholder(riskColor),
        ),
      );
    }

    return _iconPlaceholder(riskColor);
  }

  /// Colored rounded square with trade-type icon — fallback
  Widget _iconPlaceholder(Color riskColor) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: riskColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Icon(_tradeTypeIcon(), size: 26, color: riskColor),
      ),
    );
  }

  /// Format price: e.g. 27000 → "27,000"
  String _formatPrice(double price) {
    if (price >= 100000) {
      return '${(price / 100000).toStringAsFixed(1)}L';
    }
    final p = price.toInt();
    final s = p.toString();
    if (s.length <= 3) return s;
    final last3 = s.substring(s.length - 3);
    final rest = s.substring(0, s.length - 3);
    return '$rest,$last3';
  }

  Color _riskColor(String risk) {
    if (risk == 'High risk') return const Color(0xFFEF4444);
    if (risk == 'Medium risk') return const Color(0xFFF59E0B);
    return const Color(0xFF10B981);
  }

  /// Auto-detect icon from trade type and title
  IconData _tradeTypeIcon() {
    final type = trade.productionType.toLowerCase();
    final title = trade.title.toLowerCase();
    if (type.contains('poultry') || type.contains('broiler') || type.contains('chicken') || title.contains('chicken') || title.contains('bird')) {
      return Icons.set_meal_outlined;
    } else if (type.contains('dairy') || type.contains('cow') || type.contains('milk') || title.contains('milk') || title.contains('cow')) {
      return Icons.local_drink_outlined;
    } else if (type.contains('crop') || type.contains('wheat') || type.contains('rice') || title.contains('wheat') || title.contains('rice')) {
      return Icons.grass_outlined;
    } else if (type.contains('fish') || type.contains('aqua') || title.contains('fish') || title.contains('prawn')) {
      return Icons.water_outlined;
    } else if (type.contains('goat') || type.contains('sheep') || title.contains('goat') || title.contains('sheep')) {
      return Icons.pets_outlined;
    } else if (title.contains('mango') || title.contains('fruit') || type.contains('fruit') || type.contains('horticulture')) {
      return Icons.eco_outlined;
    }
    return Icons.agriculture_outlined;
  }
}
