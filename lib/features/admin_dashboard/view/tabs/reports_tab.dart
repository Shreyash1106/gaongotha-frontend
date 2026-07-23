import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mw_clothing_app/shared/theme/app_colors.dart';
import 'package:mw_clothing_app/utils/networks/toast_services/toast_services.dart';

class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key});

  String get _currentDateRange {
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 14));
    return "${DateFormat('dd MMM yyyy').format(start)} - ${DateFormat('dd MMM yyyy').format(now)}";
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Range Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 18, color: GoangotaColors.primary),
                          const SizedBox(width: 10),
                          Text(
                            _currentDateRange,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade800,
                            ),
                          ),
                        ],
                      ),
                      const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Report Cards List
                _buildReportItem(
                  title: 'User Report',
                  subtitle: 'Total Users, Activation, Growth',
                  icon: Icons.people_outline,
                ),
                const SizedBox(height: 12),
                _buildReportItem(
                  title: 'Trade Report',
                  subtitle: 'Trades, Bookings, Completions',
                  icon: Icons.storefront_outlined,
                ),
                const SizedBox(height: 12),
                _buildReportItem(
                  title: 'Order Report',
                  subtitle: 'Orders, Sales, Top Products',
                  icon: Icons.shopping_bag_outlined,
                ),
                const SizedBox(height: 12),
                _buildReportItem(
                  title: 'Revenue Report',
                  subtitle: 'Revenue, Fees, Payouts',
                  icon: Icons.monetization_on_outlined,
                ),
                const SizedBox(height: 12),
                _buildReportItem(
                  title: 'Wallet Report',
                  subtitle: 'Credits, Debits, Withdrawals',
                  icon: Icons.account_balance_wallet_outlined,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),

        // Bottom Export Action Buttons
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ToastServices.success('Export', 'Generating PDF report...');
                  },
                  icon: const Icon(Icons.picture_as_pdf_outlined, color: GoangotaColors.primary, size: 18),
                  label: const Text(
                    'Export PDF',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: GoangotaColors.primary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: GoangotaColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ToastServices.success('Export', 'Exporting Excel spreadsheet...');
                  },
                  icon: const Icon(Icons.table_chart_outlined, color: Colors.white, size: 18),
                  label: const Text(
                    'Export Excel',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GoangotaColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReportItem({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: GoangotaColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: GoangotaColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: GoangotaColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ],
      ),
    );
  }
}
