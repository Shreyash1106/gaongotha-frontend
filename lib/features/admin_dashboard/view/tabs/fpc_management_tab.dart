import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mw_clothing_app/shared/theme/app_colors.dart';
import 'package:mw_clothing_app/features/admin_dashboard/controller/admin_dashboard_controller.dart';
import 'package:mw_clothing_app/features/admin_dashboard/model/admin_models.dart';

class FpcManagementTab extends StatefulWidget {
  final AdminDashboardController controller;

  const FpcManagementTab({super.key, required this.controller});

  @override
  State<FpcManagementTab> createState() => _FpcManagementTabState();
}

class _FpcManagementTabState extends State<FpcManagementTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.controller.fetchPendingFpcs();
  }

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
                      onChanged: (val) => widget.controller.fpcMgmtSearchQuery.value = val,
                      decoration: const InputDecoration(
                        hintText: 'Search FPC by name',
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

          // List of FPCs
          Expanded(
            child: Obx(() {
              final query = widget.controller.fpcMgmtSearchQuery.value.trim().toLowerCase();
              final list = widget.controller.fpcManagementList.where((f) {
                return f.companyName.toLowerCase().contains(query) ||
                    f.region.toLowerCase().contains(query);
              }).toList();

              if (list.isEmpty) {
                return Center(
                  child: Text(
                    'No FPCs found',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final fpc = list[index];
                  return _buildFpcMgmtCard(fpc);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddFpcDialog(context);
        },
        backgroundColor: GoangotaColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add FPC',
          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildFpcMgmtCard(PendingFpcModel fpc) {
    final isActive = fpc.status == 'active';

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
            child: const Icon(Icons.business, color: GoangotaColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fpc.companyName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: GoangotaColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  fpc.region,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Farmers: ${fpc.farmerCount}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Trades: ${fpc.tradeCount}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFFE8F5E9) : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isActive ? 'Active' : 'Inactive',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isActive ? const Color(0xFF2E7D32) : Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddFpcDialog(BuildContext context) {
    final companyCtrl = TextEditingController();
    final regionCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Add FPC', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: companyCtrl,
              decoration: const InputDecoration(labelText: 'Company Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: regionCtrl,
              decoration: const InputDecoration(labelText: 'Region/Location'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (companyCtrl.text.trim().isNotEmpty) {
                widget.controller.fpcManagementList.add(
                  PendingFpcModel(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    companyName: companyCtrl.text.trim(),
                    registrationNo: 'U01100MH2026PTC000000',
                    gstNumber: '27AABCS0000A1Z1',
                    contactPerson: 'Contact Person',
                    mobileNumber: '98000 00000',
                    email: 'fpc@gmail.com',
                    region: regionCtrl.text.trim().isEmpty ? 'Kolhapur' : regionCtrl.text.trim(),
                    categories: 'Crops, Dairy',
                    appliedDate: 'Today',
                    status: 'active',
                    farmerCount: 10,
                    tradeCount: 1,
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
