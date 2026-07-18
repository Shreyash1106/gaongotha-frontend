import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/misc/trade_unit_helper.dart';
import '../controller/trades_controller.dart';

class PostUpdateScreen extends StatelessWidget {
  const PostUpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TradesController>(
      init: TradesController(),
      builder: (controller) {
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
              'Post update — Batch #24',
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
                    const Text(
                      'Day 43 - 6 Jul 2026',
                      style: TextStyle(color: Color(0xFF6B7280), fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Update type',
                      style: TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    _buildUpdateTypePills(controller),
                    const SizedBox(height: 20),
                    const Text(
                      'Caption',
                      style: TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: controller.captionController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: TradeUnitHelper.getUpdateHintText(
                          category: controller.activeDetailTrade.value?.breedOrVariety,
                          title: controller.activeDetailTrade.value?.title,
                          breedOrVariety: controller.activeDetailTrade.value?.breedOrVariety,
                        ),
                        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Color(0xFF10B981), width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Attach media',
                      style: TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    _buildAttachMediaZone(controller),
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
                        onPressed: controller.isSubmittingUpdate.value
                            ? null
                            : () => controller.submitPostUpdate(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: controller.isSubmittingUpdate.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Text(
                                'Post update',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

  Widget _buildUpdateTypePills(TradesController controller) {
    final types = ['Text', 'Photo', 'Video', 'Milestone'];
    return Obx(() {
      return Row(
        children: types.map((type) {
          final isSelected = controller.selectedUpdateType.value == type;
          return GestureDetector(
            onTap: () => controller.selectUpdateType(type),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF10B981) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? const Color(0xFF10B981) : const Color(0xFFE5E7EB),
                ),
              ),
              child: Text(
                type,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF4B5563),
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      );
    });
  }

  Widget _buildAttachMediaZone(TradesController controller) {
    return Obx(() {
      final hasMedia = controller.attachedMediaPath.value.isNotEmpty;
      return GestureDetector(
        onTap: () => controller.attachMedia(),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasMedia ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                hasMedia ? Icons.check_circle_outline : Icons.camera_alt_outlined,
                color: hasMedia ? const Color(0xFF10B981) : const Color(0xFF9CA3AF),
                size: 36,
              ),
              const SizedBox(height: 10),
              Text(
                hasMedia ? 'Media attached (${controller.attachedMediaPath.value})' : 'Tap to attach photo or video',
                style: TextStyle(
                  color: hasMedia ? const Color(0xFF065F46) : const Color(0xFF6B7280),
                  fontSize: 14,
                  fontWeight: hasMedia ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
