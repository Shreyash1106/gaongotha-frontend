import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mw_clothing_app/shared/theme/app_colors.dart';
import 'package:mw_clothing_app/features/admin_dashboard/controller/admin_dashboard_controller.dart';
import 'package:mw_clothing_app/features/admin_dashboard/model/admin_models.dart';

class FarmerManagementTab extends StatefulWidget {
  final AdminDashboardController controller;

  const FarmerManagementTab({super.key, required this.controller});

  @override
  State<FarmerManagementTab> createState() => _FarmerManagementTabState();
}

class _FarmerManagementTabState extends State<FarmerManagementTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          // Header / Search Bar & Filter
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => widget.controller.farmerMgmtSearchQuery.value = val,
                      decoration: const InputDecoration(
                        hintText: 'Search farmer by name or mobile',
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
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Icon(Icons.tune_outlined, color: GoangotaColors.text, size: 20),
                ),
              ],
            ),
          ),

          // Filter Chips
          Obx(() {
            final filter = widget.controller.farmerMgmtStatusFilter.value;
            final allFarmers = widget.controller.farmerManagementList;
            final allCount = allFarmers.length;
            final activeCount = allFarmers.where((f) => f.status.toLowerCase() == 'active').length;
            final inactiveCount = allFarmers.where((f) => f.status.toLowerCase() == 'inactive').length;
            final blockedCount = allFarmers.where((f) => f.status.toLowerCase() == 'blocked').length;

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  _buildFilterChip('All ($allCount)', 'all', filter),
                  const SizedBox(width: 8),
                  _buildFilterChip('Active ($activeCount)', 'active', filter),
                  const SizedBox(width: 8),
                  _buildFilterChip('Inactive ($inactiveCount)', 'inactive', filter),
                  const SizedBox(width: 8),
                  _buildFilterChip('Blocked ($blockedCount)', 'blocked', filter),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),

          // List of Farmers
          Expanded(
            child: Obx(() {
              final statusFilter = widget.controller.farmerMgmtStatusFilter.value;
              final query = widget.controller.farmerMgmtSearchQuery.value.trim().toLowerCase();

              var list = widget.controller.farmerManagementList.toList();

              if (statusFilter != 'all') {
                list = list.where((f) => f.status.toLowerCase() == statusFilter).toList();
              }

              if (query.isNotEmpty) {
                list = list.where((f) {
                  return f.fullName.toLowerCase().contains(query) ||
                      f.mobileNumber.contains(query) ||
                      f.village.toLowerCase().contains(query);
                }).toList();
              }

              if (list.isEmpty) {
                return Center(
                  child: Text(
                    'No farmers found',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final farmer = list[index];
                  return _buildFarmerMgmtCard(farmer);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddFarmerDialog(context);
        },
        backgroundColor: GoangotaColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Farmer',
          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, String currentFilter) {
    final isSelected = currentFilter == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.grey.shade700,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          fontSize: 12,
        ),
      ),
      selected: isSelected,
      selectedColor: GoangotaColors.primary,
      backgroundColor: Colors.white,
      side: BorderSide(color: isSelected ? GoangotaColors.primary : Colors.grey.shade300),
      onSelected: (_) => widget.controller.farmerMgmtStatusFilter.value = value,
    );
  }

  Widget _buildFarmerMgmtCard(PendingFarmerModel farmer) {
    Color badgeBg = const Color(0xFFE8F5E9);
    Color badgeTextColor = const Color(0xFF2E7D32);
    String statusLabel = 'Active';

    if (farmer.status == 'inactive') {
      badgeBg = const Color(0xFFFFEBEE);
      badgeTextColor = const Color(0xFFC62828);
      statusLabel = 'Inactive';
    } else if (farmer.status == 'blocked') {
      badgeBg = Colors.grey.shade200;
      badgeTextColor = Colors.grey.shade800;
      statusLabel = 'Blocked';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: GoangotaColors.primary.withOpacity(0.1),
            child: const Icon(Icons.person, color: GoangotaColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  farmer.fullName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: GoangotaColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  farmer.village,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                Text(
                  farmer.category,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              statusLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: badgeTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddFarmerDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final villageCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Add Farmer', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: villageCtrl,
              decoration: const InputDecoration(labelText: 'Village'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                widget.controller.farmerManagementList.add(
                  PendingFarmerModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    fullName: nameCtrl.text.trim(),
                    mobileNumber: '99999 88888',
                    aadharNumber: 'XXXX XXXX 0000',
                    dateOfBirth: '01 Jan 1990',
                    village: villageCtrl.text.trim().isEmpty ? 'Kolhapur' : villageCtrl.text.trim(),
                    category: 'Dairy Farming',
                    experience: '5 Years',
                    appliedDate: 'Today',
                    status: 'active',
                  ),
                );
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: GoangotaColors.primary),
            child: const Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
