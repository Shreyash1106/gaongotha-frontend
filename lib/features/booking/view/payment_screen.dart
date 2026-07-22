import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../marketplace/controller/marketplace_controller.dart';
import '../controller/booking_controller.dart';

class PaymentScreen extends StatelessWidget {
  final MarketplaceTradeItem? tradeItem;
  const PaymentScreen({super.key, this.tradeItem});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BookingController>(
      init: Get.isRegistered<BookingController>()
          ? Get.find<BookingController>()
          : Get.put(BookingController()),
      initState: (_) {
        if (tradeItem != null && Get.isRegistered<BookingController>()) {
          Get.find<BookingController>().initTradeDetails(tradeItem!);
        }
      },
      builder: (controller) {
        if (tradeItem != null && (controller.tradeId.value.isEmpty || controller.tradeId.value != tradeItem!.id)) {
          controller.initTradeDetails(tradeItem!);
        }
        return Scaffold(
          backgroundColor: const Color(0xFFF6F8FA),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF1F2937), size: 20),
              onPressed: () => AppRouter.pop(),
            ),
            title: const Text(
              'Payment',
              style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryCard(controller),
                    const SizedBox(height: 24),
                    const Text(
                      'Select payment method',
                      style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentMethodsList(controller),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.lock_outline, color: Color(0xFF6B7280), size: 16),
                        SizedBox(width: 6),
                        Text(
                          'Secured & encrypted payment',
                          style: TextStyle(color: Color(0xFF6B7280), fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -4)),
                      ],
                    ),
                    child: Obx(() {
                      return ElevatedButton(
                        onPressed: controller.isProcessingPayment.value
                            ? null
                            : () => controller.confirmAndPay(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: controller.isProcessingPayment.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : Text(
                                'Pay ₹${controller.inputAdvancePayable.value.toInt()}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(BookingController controller) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() => Text(
                '${controller.tradeTitle.value} — ${controller.batchNumber.value}',
                style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
              )),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Input advance amount', style: TextStyle(color: Color(0xFF6B7280), fontSize: 14)),
              Obx(() => Text('₹${controller.inputAdvancePayable.value.toInt()}', style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w600))),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('Platform fee', style: TextStyle(color: Color(0xFF6B7280), fontSize: 14)),
              Text('₹0', style: TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: Color(0xFFE5E7EB), height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total payable', style: TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold)),
              Obx(() => Text('₹${controller.inputAdvancePayable.value.toInt()}', style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodsList(BookingController controller) {
    final methods = [
      {'title': 'UPI', 'icon': Icons.account_balance_wallet_outlined, 'subtitle': null},
      {'title': 'Credit / debit card', 'icon': Icons.credit_card, 'subtitle': null},
      {'title': 'Net banking', 'icon': Icons.account_balance_outlined, 'subtitle': null},
      {'title': 'Wallet balance', 'icon': Icons.account_balance_wallet, 'subtitle': '₹34,500 available'},
    ];

    return Obx(() {
      return Column(
        children: methods.map((m) {
          final title = m['title'] as String;
          final subtitle = m['subtitle'] as String?;
          final icon = m['icon'] as IconData;
          final isSelected = controller.selectedPaymentMethod.value == title;

          return GestureDetector(
            onTap: () => controller.selectPaymentMethod(title),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFECFDF5) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? const Color(0xFF10B981) : const Color(0xFFE5E7EB),
                  width: isSelected ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, color: isSelected ? const Color(0xFF065F46) : const Color(0xFF6B7280), size: 22),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: isSelected ? const Color(0xFF065F46) : const Color(0xFF111827),
                            fontSize: 15,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
                        width: isSelected ? 6 : 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      );
    });
  }
}
