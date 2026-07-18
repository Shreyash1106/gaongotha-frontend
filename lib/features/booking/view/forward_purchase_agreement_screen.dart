import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../marketplace/controller/marketplace_controller.dart';
import '../controller/booking_controller.dart';

class ForwardPurchaseAgreementScreen extends StatelessWidget {
  final MarketplaceTradeItem? tradeItem;
  const ForwardPurchaseAgreementScreen({super.key, this.tradeItem});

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
        if (tradeItem != null && controller.tradeId.value.isEmpty) {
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
              'Review & sign Forward Purchase Agreement',
              style: TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.bold),
              maxLines: 2,
              textAlign: TextAlign.center,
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
                    _buildContractDetailsCard(controller),
                    const SizedBox(height: 20),
                    _buildDisclosureSection(),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () {},
                      child: Row(
                        children: const [
                          Icon(Icons.arrow_back_ios, color: Color(0xFF10B981), size: 14),
                          SizedBox(width: 4),
                          Text(
                            'View full Forward Purchase Agreement (PDF)',
                            style: TextStyle(color: Color(0xFF10B981), fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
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
                    child: ElevatedButton(
                      onPressed: () => controller.proceedToPayment(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Confirm & proceed to payment',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContractDetailsCard(BookingController controller) {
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
          _buildRow('Input advance payable', '₹${controller.inputAdvancePayable.value.toInt()}'),
          const SizedBox(height: 12),
          _buildRow('Contract duration', controller.contractDuration.value),
          const SizedBox(height: 12),
          _buildRow('FPC (Contracted Service Provider)', controller.fpcName.value),
          const SizedBox(height: 12),
          _buildRow('Lot identifier', controller.lotIdentifier.value),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
          ),
        ),
        Expanded(
          flex: 5,
          child: Text(
            value,
            style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w600),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildDisclosureSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Ownership & risk disclosure',
          style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        Text(
          'You are purchasing direct ownership of 100 broiler birds housed in Shed B-14, a lot physically segregated from every other buyer\'s birds — not a share in a pooled flock or investment scheme. AgriExec Partners acts only as your paid Contracted Service Provider to procure, rear and sell these birds, for a flat, fixed fee agreed below; its fee does not change based on how the sale turns out. You bear the full risk of loss on this lot, including mortality, disease, or a below-estimate sale price, and this risk is never offset using another buyer\'s birds or proceeds. The ₹16,500 market price estimate is indicative only and not guaranteed. The input advance is non-refundable once the grow-out cycle begins, except as set out in the force-majeure clause. You may request an inspection, decline the proposed sale terms, or end this agreement per the notice terms in the full contract.',
          style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, height: 1.5),
        ),
      ],
    );
  }
}
