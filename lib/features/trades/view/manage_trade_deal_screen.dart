import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/navigation/app_routes.dart';
import '../../../../utils/navigation/route_manager.dart';
import '../../../../utils/widgets/app_network_image.dart';
import '../../../../utils/misc/trade_unit_helper.dart';
import '../../dashboard_fpc/controller/fpc_dashboard_controller.dart';
import '../../dashboard_farmer_partner/controller/farmer_partner_dashboard_controller.dart';
import '../controller/trades_controller.dart';
import '../model/trade_model.dart';

class ManageTradeDealScreen extends StatefulWidget {
  final dynamic extra;
  const ManageTradeDealScreen({super.key, this.extra});

  @override
  State<ManageTradeDealScreen> createState() => _ManageTradeDealScreenState();
}

class _ManageTradeDealScreenState extends State<ManageTradeDealScreen> {
  String? initialTradeId;

  @override
  void initState() {
    super.initState();
    final controller = Get.isRegistered<TradesController>()
        ? Get.find<TradesController>()
        : Get.put(TradesController());

    TradeModel? initialModel;
    if (widget.extra is TradeModel) {
      initialModel = widget.extra as TradeModel;
      initialTradeId = initialModel.id;
    } else if (widget.extra is FarmerPartnerBatch) {
      final b = widget.extra as FarmerPartnerBatch;
      initialTradeId = b.id;
      initialModel = b.rawTradeModel;
    } else if (widget.extra is FpcBatchDeal) {
      final d = widget.extra as FpcBatchDeal;
      initialTradeId = d.id;
      initialModel = d.rawTradeModel;
    } else if (widget.extra is String) {
      initialTradeId = widget.extra as String;
    } else if (widget.extra is Map && (widget.extra as Map)['id'] != null) {
      initialTradeId = (widget.extra as Map)['id'].toString();
    }

    if (initialModel != null) {
      if (controller.activeDetailTrade.value?.id != initialModel.id) {
        controller.activeDetailTrade.value = initialModel;
      }
    }

    if (initialTradeId != null && initialTradeId!.isNotEmpty && !initialTradeId!.startsWith('trade_')) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.fetchTradeDetail(initialTradeId!);
        controller.fetchTradeUpdates(initialTradeId!);
      });
    }
  }

  TradeModel? _getLiveTrade(TradesController controller) {
    final active = controller.activeDetailTrade.value;
    if (active != null && (initialTradeId == null || active.id == initialTradeId)) {
      return active;
    }
    if (widget.extra is TradeModel) return widget.extra as TradeModel;
    if (widget.extra is FarmerPartnerBatch) return (widget.extra as FarmerPartnerBatch).rawTradeModel;
    if (widget.extra is FpcBatchDeal) return (widget.extra as FpcBatchDeal).rawTradeModel;
    return active;
  }

  String _getTitle(TradeModel? trade) {
    if (trade != null) {
      final identifier = trade.lotIdentifier.isNotEmpty && trade.lotIdentifier != 'null'
          ? trade.lotIdentifier
          : 'Lot #${trade.tradeCode}';
      return '${trade.title} — $identifier';
    }
    if (widget.extra is FarmerPartnerBatch) {
      final b = widget.extra as FarmerPartnerBatch;
      return '${b.title} — ${b.batchNumber}';
    }
    if (widget.extra is FpcBatchDeal) {
      final d = widget.extra as FpcBatchDeal;
      return '${d.title} — ${d.batchNumber}';
    }
    return 'Manage Trade Deal';
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TradesController>(
      init: Get.isRegistered<TradesController>() ? Get.find<TradesController>() : TradesController(),
      builder: (controller) {
        return Obx(() {
          final trade = _getLiveTrade(controller);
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
                _getTitle(trade),
                style: const TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
              ),
              centerTitle: true,
            ),
            body: Stack(
              children: [
                RefreshIndicator(
                  onRefresh: () async {
                    final tId = trade?.id ?? initialTradeId ?? '';
                    if (tId.isNotEmpty) {
                      await controller.fetchTradeDetail(tId);
                      await controller.fetchTradeUpdates(tId);
                    }
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (controller.isLoadingDetailTrade.value)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: LinearProgressIndicator(
                              backgroundColor: Color(0xFFE5E7EB),
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                              minHeight: 3,
                            ),
                          ),
                        _buildDetailsSummaryCard(trade),
                        const SizedBox(height: 20),
                        _buildDealStatusSection(controller, trade),
                        const SizedBox(height: 24),
                        _buildRecentUpdatesSection(controller),
                      ],
                    ),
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
                        onPressed: () => AppRouter.push(AppRoutes.postUpdate, extra: trade),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text(
                          'Post an update',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  Widget _buildDetailsSummaryCard(TradeModel? trade) {
    String buyerName = 'Not booked yet';
    if (trade != null && trade.buyerName != null && trade.buyerName!.trim().isNotEmpty && trade.buyerName != 'null') {
      buyerName = trade.buyerName!.trim();
    } else if (trade != null && trade.bookedSlots > 0) {
      buyerName = 'Assigned Buyer';
    } else if (widget.extra is FpcBatchDeal && (widget.extra as FpcBatchDeal).buyerName != null && (widget.extra as FpcBatchDeal).buyerName!.isNotEmpty) {
      buyerName = (widget.extra as FpcBatchDeal).buyerName!;
    }

    double advance = 0.0;
    if (trade != null) {
      advance = trade.inputAdvance;
    } else if (widget.extra is FpcBatchDeal && (widget.extra as FpcBatchDeal).inputAdvance != null) {
      advance = (widget.extra as FpcBatchDeal).inputAdvance!;
    }

    String farmerName = 'Assigned Partner';
    if (trade != null && trade.farmerName != null && trade.farmerName!.trim().isNotEmpty && trade.farmerName != 'null') {
      farmerName = trade.farmerName!.trim();
    } else if (widget.extra is FarmerPartnerBatch && (widget.extra as FarmerPartnerBatch).fpcName.isNotEmpty) {
      farmerName = (widget.extra as FarmerPartnerBatch).fpcName;
    } else if (widget.extra is FpcBatchDeal && (widget.extra as FpcBatchDeal).farmerPartnerName != null && (widget.extra as FpcBatchDeal).farmerPartnerName!.isNotEmpty) {
      farmerName = (widget.extra as FpcBatchDeal).farmerPartnerName!;
    }

    String location = 'Maharashtra';
    if (trade != null && trade.location != null && trade.location!.trim().isNotEmpty && trade.location != 'null') {
      location = trade.location!.trim();
    } else if (widget.extra is FarmerPartnerBatch) {
      location = (widget.extra as FarmerPartnerBatch).farmLocation;
    } else if (widget.extra is FpcBatchDeal && (widget.extra as FpcBatchDeal).rawTradeModel?.location != null) {
      location = (widget.extra as FpcBatchDeal).rawTradeModel!.location!;
    }

    String? coverImage;
    if (trade != null && trade.coverImage != null && trade.coverImage!.trim().isNotEmpty && trade.coverImage != 'null') {
      coverImage = trade.coverImage!.trim();
    } else if (widget.extra is FarmerPartnerBatch && (widget.extra as FarmerPartnerBatch).coverImage != null) {
      coverImage = (widget.extra as FarmerPartnerBatch).coverImage;
    } else if (widget.extra is FpcBatchDeal && (widget.extra as FpcBatchDeal).coverImage != null) {
      coverImage = (widget.extra as FpcBatchDeal).coverImage;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          if (coverImage != null && coverImage.isNotEmpty && coverImage != 'null') ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AppNetworkImage(
                url: coverImage.startsWith('http')
                    ? coverImage
                    : "https://gaongotha-storage.s3.ap-south-1.amazonaws.com/$coverImage",
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
          ],
          _buildInfoRow('Buyer', buyerName),
          const SizedBox(height: 12),
          _buildInfoRow('Input advance received', '₹${advance.toInt()}'),
          const SizedBox(height: 12),
          _buildInfoRow('Farmer partner', farmerName),
          const SizedBox(height: 12),
          _buildInfoRow('Farm location', location),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w600),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildDealStatusSection(TradesController controller, TradeModel? trade) {
    final milestones = TradeUnitHelper.getDealMilestones(
      category: trade?.breedOrVariety,
      title: trade?.title ?? _getTitle(trade),
      breedOrVariety: trade?.breedOrVariety,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Deal status',
          style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(milestones.length, (index) {
              final status = milestones[index];
              final isCompleted = index < controller.currentDealStatusIndex.value;
              final isActive = index == controller.currentDealStatusIndex.value;

              Color bgColor;
              Color textColor;
              if (isActive) {
                bgColor = const Color(0xFF10B981);
                textColor = Colors.white;
              } else if (isCompleted) {
                bgColor = const Color(0xFFD1FAE5);
                textColor = const Color(0xFF065F46);
              } else {
                bgColor = const Color(0xFFF3F4F6);
                textColor = const Color(0xFF9CA3AF);
              }

              return Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isCompleted) ...[
                      const Icon(Icons.check, color: Color(0xFF065F46), size: 14),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      status,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentUpdatesSection(TradesController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent updates posted',
          style: TextStyle(color: Color(0xFF111827), fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (controller.isLoadingUpdates.value) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: CircularProgressIndicator(color: Color(0xFF10B981)),
              ),
            );
          }
          if (controller.recentUpdates.isEmpty) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: const Text(
                'No updates posted yet for this cycle.',
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 13),
              ),
            );
          }
          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.recentUpdates.length,
            itemBuilder: (context, index) {
              final update = controller.recentUpdates[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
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
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: const Color(0xFFD1FAE5),
                          child: Text(
                            update.authorInitials,
                            style: const TextStyle(color: Color(0xFF065F46), fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${update.authorName} - ${update.dayLabel} • ${update.updateType}',
                            style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      update.caption,
                      style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13, height: 1.4),
                    ),
                    if (update.imageUrl != null && update.imageUrl!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: AppNetworkImage(
                              url: update.imageUrl!,
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _showZoomableImage(context, update.imageUrl!),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else if (update.videoUrl != null && update.videoUrl!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 160,
                          width: double.infinity,
                          color: Colors.black87,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [Colors.black.withOpacity(0.6), Colors.black.withOpacity(0.8)],
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                    ),
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.play_circle_fill,
                                color: Colors.white,
                                size: 54,
                              ),
                              Positioned(
                                bottom: 10,
                                left: 10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.6),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.videocam, color: Colors.white, size: 12),
                                      SizedBox(width: 4),
                                      Text(
                                        "Video Update",
                                        style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        }),
      ],
    );
  }

  void _showZoomableImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.9),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              // Main Zoomable Image Viewer
              Positioned.fill(
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Center(
                    child: AppNetworkImage(
                      url: imageUrl,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),
              ),
              // Close Button
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                right: 16,
                child: CircleAvatar(
                  backgroundColor: Colors.black.withOpacity(0.5),
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
