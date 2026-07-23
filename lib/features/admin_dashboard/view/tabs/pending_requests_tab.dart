import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mw_clothing_app/shared/theme/app_colors.dart';
import 'package:mw_clothing_app/features/admin_dashboard/controller/admin_dashboard_controller.dart';
import 'package:mw_clothing_app/features/admin_dashboard/model/admin_models.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/details/farmer_details_screen.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/details/fpc_details_screen.dart';

class PendingRequestsTab extends StatefulWidget {
  final AdminDashboardController controller;

  const PendingRequestsTab({super.key, required this.controller});

  @override
  State<PendingRequestsTab> createState() => _PendingRequestsTabState();
}

class _PendingRequestsTabState extends State<PendingRequestsTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.controller.fetchPendingFarmers();
    widget.controller.fetchPendingFpcs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top Segmented Tab Switcher (Farmers / FPC)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Obx(() => Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      widget.controller.pendingTypeFilter.value = 'farmers';
                      widget.controller.fetchPendingFarmers();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: widget.controller.pendingTypeFilter.value == 'farmers'
                            ? GoangotaColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Farmers (${widget.controller.pendingFarmers.length})',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: widget.controller.pendingTypeFilter.value == 'farmers'
                              ? Colors.white
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      widget.controller.pendingTypeFilter.value = 'fpc';
                      widget.controller.fetchPendingFpcs();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: widget.controller.pendingTypeFilter.value == 'fpc'
                            ? GoangotaColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'FPC (${widget.controller.pendingFpcs.length})',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: widget.controller.pendingTypeFilter.value == 'fpc'
                              ? Colors.white
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )),
          ),
        ),

        // Search Bar & Filter Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => widget.controller.pendingSearchQuery.value = val,
                    decoration: const InputDecoration(
                      hintText: 'Search farmer by name or village',
                      hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                      prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.tune_outlined, color: GoangotaColors.text, size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Content List
        Expanded(
          child: Obx(() {
            final isFarmers = widget.controller.pendingTypeFilter.value == 'farmers';
            final query = widget.controller.pendingSearchQuery.value.trim().toLowerCase();

            if (isFarmers) {
              final list = widget.controller.pendingFarmers.where((f) {
                return f.fullName.toLowerCase().contains(query) ||
                    f.village.toLowerCase().contains(query) ||
                    f.category.toLowerCase().contains(query);
              }).toList();

              if (list.isEmpty) {
                return _buildEmptyState('No pending farmer requests');
              }

              return RefreshIndicator(
                color: GoangotaColors.primary,
                onRefresh: () async {
                  widget.controller.fetchPendingFarmers();
                  widget.controller.fetchPendingFpcs();
                },
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final farmer = list[index];
                    return _buildFarmerCard(context, farmer);
                  },
                ),
              );
            } else {
              final list = widget.controller.pendingFpcs.where((f) {
                return f.companyName.toLowerCase().contains(query) ||
                    f.region.toLowerCase().contains(query) ||
                    f.contactPerson.toLowerCase().contains(query);
              }).toList();

              if (list.isEmpty) {
                return _buildEmptyState('No pending FPC requests');
              }

              return RefreshIndicator(
                color: GoangotaColors.primary,
                onRefresh: () async {
                  widget.controller.fetchPendingFarmers();
                  widget.controller.fetchPendingFpcs();
                },
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final fpc = list[index];
                    return _buildFpcCard(context, fpc);
                  },
                ),
              );
            }
          }),
        ),
      ],
    );
  }

  Widget _buildFarmerCard(BuildContext context, PendingFarmerModel farmer) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FarmerDetailsScreen(farmer: farmer)),
        );
        widget.controller.fetchPendingFarmers();
        widget.controller.fetchPendingFpcs();
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: GoangotaColors.primary.withOpacity(0.1),
              child: const Icon(Icons.person, color: GoangotaColors.primary, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        farmer.fullName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: GoangotaColors.text,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Pending',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFE65100),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Village: ${farmer.village.split(',').first}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  Text(
                    'Category: ${farmer.category}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  Text(
                    'Applied: ${farmer.appliedDate}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFpcCard(BuildContext context, PendingFpcModel fpc) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => FpcDetailsScreen(fpc: fpc)),
        );
        widget.controller.fetchPendingFarmers();
        widget.controller.fetchPendingFpcs();
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: GoangotaColors.primary.withOpacity(0.1),
              child: const Icon(Icons.business, color: GoangotaColors.primary, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        fpc.companyName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: GoangotaColors.text,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Pending',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFE65100),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    fpc.region,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  Text(
                    'Applied: ${fpc.appliedDate}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 50, color: Colors.grey.shade400),
          const SizedBox(height: 10),
          Text(
            message,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
