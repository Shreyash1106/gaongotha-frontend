import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:mw_clothing_app/utils/misc/extensions.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/widgets/status_badge.dart';

class CustomCards extends StatelessWidget {
  final dynamic order;
  final VoidCallback? onTap;

  const CustomCards({super.key, required this.order, this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order["bill_number"] ??
                            "Order #${order["order_id"] ?? ''}",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      4.height,
                      Text(
                        "Placed on : ${_formatOrderDate(order["order_date"])}",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.textGreyColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                8.width,
                Text(
                  "${context.currencySymbol} ${order["grand_total"] ?? ''}",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            12.height,
            Row(
              children: [
                StatusBadge(
                  status: order["order_status"] ?? '',
                  label: order["order_status"]
                      .toString()
                      .toFirstLetterCapital(),
                  borderRadius: 9,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _formatOrderDate(String? date) {
  if (date == null || date.isEmpty) return '';
  final parsedDate = DateTime.parse(date).toLocal();
  return DateFormat("dd MMM yyyy").format(parsedDate);
}
