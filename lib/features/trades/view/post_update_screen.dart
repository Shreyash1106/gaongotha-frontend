import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/misc/trade_unit_helper.dart';
import '../controller/trades_controller.dart';
import '../model/trade_model.dart';

class PostUpdateScreen extends StatelessWidget {
  final Object? extra;
  const PostUpdateScreen({super.key, this.extra});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController());

    if (extra is TradeModel) {
      controller.activeDetailTrade.value = extra as TradeModel;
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
        title: Text(
          'Post update — ${controller.activeDetailTrade.value?.title ?? ''}',
          style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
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
                Text(
                  'Day ${controller.getUpdateDay(controller.activeDetailTrade.value, DateTime.now())} - ${DateFormat('d MMM yyyy').format(DateTime.now())}',
                  style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13, fontWeight: FontWeight.w500),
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
                _buildAttachMediaZone(context, controller),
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
  }

  Widget _buildUpdateTypePills(TradesController controller) {
    final types = ['Text', 'Photo', 'Video'];
    return Obx(() {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: types.map((type) {
          final isSelected = controller.selectedUpdateType.value == type;
          return GestureDetector(
            onTap: () {
              controller.selectUpdateType(type);
              controller.attachedMediaPath.value = '';
              controller.pickedFileBytes = null;
            },
            child: Container(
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

  Widget _buildAttachMediaZone(BuildContext context, TradesController controller) {
    return Obx(() {
      final type = controller.selectedUpdateType.value;
      if (type == 'Text') {
        return const SizedBox.shrink();
      }
      final isVideo = type == 'Video';
      final hasMedia = controller.attachedMediaPath.value.isNotEmpty;

      String displayPath = controller.attachedMediaPath.value;
      if (displayPath.contains('/')) {
        displayPath = displayPath.split('/').last;
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text(
            'Attach media',
            style: TextStyle(color: Color(0xFF111827), fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (hasMedia)
            _buildMediaPreview(context, controller, isVideo, displayPath)
          else
            GestureDetector(
              onTap: () => controller.attachMedia(context, isVideo: isVideo),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFD1D5DB),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isVideo ? Icons.play_circle_outline : Icons.camera_alt_outlined,
                      color: const Color(0xFF9CA3AF),
                      size: 36,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      isVideo ? 'Tap to attach video' : 'Tap to attach photo',
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildMediaPreview(BuildContext context, TradesController controller, bool isVideo, String displayPath) {
    final bytes = controller.pickedFileBytes;
    final path = controller.attachedMediaPath.value;

    if (!isVideo) {
      Widget imageWidget;
      if (bytes != null && bytes.isNotEmpty) {
        imageWidget = Image.memory(
          Uint8List.fromList(bytes),
          fit: BoxFit.cover,
          width: double.infinity,
          height: 220,
        );
      } else if (!kIsWeb && path.isNotEmpty && File(path).existsSync()) {
        imageWidget = Image.file(
          File(path),
          fit: BoxFit.cover,
          width: double.infinity,
          height: 220,
        );
      } else if (path.startsWith('http://') || path.startsWith('https://')) {
        imageWidget = Image.network(
          path,
          fit: BoxFit.cover,
          width: double.infinity,
          height: 220,
        );
      } else {
        imageWidget = Container(
          height: 220,
          color: const Color(0xFFF3F4F6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.image, size: 48, color: Color(0xFF10B981)),
              const SizedBox(height: 8),
              Text(
                'Photo Attached\n($displayPath)',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF374151), fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ],
          ),
        );
      }

      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF10B981), width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              imageWidget,
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.2),
                        Colors.transparent,
                        Colors.black.withOpacity(0.6),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: InkWell(
                  onTap: () {
                    controller.attachedMediaPath.value = '';
                    controller.pickedFileBytes = null;
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, color: Colors.white, size: 18),
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: 14,
                right: 14,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.check_circle, color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text('Photo Selected', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => controller.attachMedia(context, isVideo: false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.edit, color: Color(0xFF111827), size: 14),
                            SizedBox(width: 4),
                            Text('Change', style: TextStyle(color: Color(0xFF111827), fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF111827),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF10B981), width: 2),
        ),
        child: Column(
          children: [
            const Icon(Icons.video_library_rounded, color: Color(0xFF10B981), size: 48),
            const SizedBox(height: 10),
            Text(
              displayPath,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 4),
            const Text(
              'Video Attached',
              style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => controller.attachMedia(context, isVideo: true),
                  icon: const Icon(Icons.refresh, size: 16, color: Colors.white),
                  label: const Text('Change Video', style: TextStyle(color: Colors.white, fontSize: 13)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white54),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: () {
                    controller.attachedMediaPath.value = '';
                    controller.pickedFileBytes = null;
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                ),
              ],
            ),
          ],
        ),
      );
    }
  }
}
