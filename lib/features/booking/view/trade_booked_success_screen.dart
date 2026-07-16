import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../controller/booking_controller.dart';

class TradeBookedSuccessScreen extends StatelessWidget {
  const TradeBookedSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BookingController>(
      init: BookingController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: const Color(0xFFF6F8FA),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD1FAE5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check, color: Color(0xFF10B981), size: 44),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Trade booked successfully',
                    style: TextStyle(color: Color(0xFF111827), fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Obx(() => Text(
                        'Your contract for ${controller.tradeTitle.value} — ${controller.batchNumber.value} is confirmed. ${controller.fpcName.value.replaceAll(' Pvt Ltd', '')} will begin execution shortly.',
                        style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14, height: 1.5),
                        textAlign: TextAlign.center,
                      )),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Obx(() => _buildRow('Contract ID', controller.contractId.value)),
                        const SizedBox(height: 14),
                        Obx(() => _buildRow('Amount paid', '₹${controller.inputAdvancePayable.value.toInt()}')),
                        const SizedBox(height: 14),
                        Obx(() => _buildRow('Expected completion', controller.expectedCompletion.value)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => controller.viewMyTrades(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('View my trades', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => controller.downloadReceipt(),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Download receipt', style: TextStyle(color: Color(0xFF10B981), fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
