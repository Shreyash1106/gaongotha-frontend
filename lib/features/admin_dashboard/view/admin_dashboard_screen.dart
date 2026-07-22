import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mw_clothing_app/shared/theme/app_colors.dart';
import 'package:mw_clothing_app/utils/dependency_locator.dart';
import 'package:mw_clothing_app/utils/service/app_state_service.dart';
import 'package:mw_clothing_app/features/admin_dashboard/controller/admin_dashboard_controller.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/tabs/admin_home_tab.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/tabs/pending_requests_tab.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/tabs/farmer_management_tab.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/tabs/fpc_management_tab.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/tabs/trade_management_tab.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/tabs/marketplace_products_tab.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/tabs/orders_tab.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/tabs/wallet_management_tab.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/tabs/reports_tab.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/tabs/send_notification_tab.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/tabs/settings_tab.dart';
import 'package:mw_clothing_app/features/admin_dashboard/view/tabs/audit_logs_tab.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> with SingleTickerProviderStateMixin {
  late final AdminDashboardController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(getIt<AdminDashboardController>());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: GoangotaColors.primary,
        elevation: 0,
        centerTitle: false,
        title: Obx(() => Text(
          _getAppBarTitle(controller.selectedTabIndex.value),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontSize: 18,
          ),
        )),
        actions: [
          IconButton(
            tooltip: 'Audit Logs',
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () {
              controller.selectedTabIndex.value = 11; // Audit Logs
            },
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              _showLogoutDialog(context);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final index = controller.selectedTabIndex.value;
          return IndexedStack(
            index: index,
            children: [
              // Index 0: Dashboard Overview (Screen 2)
              AdminHomeTab(
                controller: controller,
                onNavigateTab: (targetIndex) {
                  controller.selectedTabIndex.value = targetIndex;
                },
              ),
              // Index 1: Pending Requests (Screens 3 & 6)
              PendingRequestsTab(controller: controller),
              // Index 2: Farmer Management (Screen 8)
              FarmerManagementTab(controller: controller),
              // Index 3: FPC Management (Screen 9)
              FpcManagementTab(controller: controller),
              // Index 4: Trade Management (Screen 10)
              TradeManagementTab(controller: controller),
              // Index 5: Marketplace Products (Screen 12)
              MarketplaceProductsTab(controller: controller),
              // Index 6: Orders (Screen 13)
              OrdersTab(controller: controller),
              // Index 7: Wallet Management (Screen 14)
              WalletManagementTab(controller: controller),
              // Index 8: Reports (Screen 15)
              const ReportsTab(),
              // Index 9: Send Notification (Screen 16)
              SendNotificationTab(controller: controller),
              // Index 10: Settings (Screen 17)
              const SettingsTab(),
              // Index 11: Audit Logs (Screen 18)
              AuditLogsTab(controller: controller),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Container(
      padding: const EdgeInsets.all(18.0),
      decoration: const BoxDecoration(
        color: GoangotaColors.primary,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'System Approvals Overview',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Pending',
                  count: controller.pendingCount.value,
                  color: GoangotaColors.amberSoftText,
                  bgColor: GoangotaColors.amberSoftBg,
                  filterType: 'pending',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  title: 'Approved',
                  count: controller.approvedCount.value,
                  color: GoangotaColors.primarySoftText,
                  bgColor: GoangotaColors.primarySoftBg,
                  filterType: 'approved',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  title: 'Rejected',
                  count: controller.rejectedCount.value,
                  color: GoangotaColors.redSoftText,
                  bgColor: GoangotaColors.redSoftBg,
                  filterType: 'rejected',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required Color color,
    required Color bgColor,
    required String filterType,
  }) {
    final isSelected = controller.selectedFilter.value == filterType;
    return GestureDetector(
      onTap: () {
        controller.setFilter(isSelected ? 'all' : filterType);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 8.0),
        decoration: BoxDecoration(
          color: isSelected ? color : bgColor,
          borderRadius: BorderRadius.circular(14),
          border: isSelected
              ? Border.all(color: GoangotaColors.white, width: 2)
              : Border.all(color: Colors.transparent),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: isSelected ? GoangotaColors.white : color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? GoangotaColors.white.withOpacity(0.9) : GoangotaColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 18.0, bottom: 8.0),
      child: Container(
        decoration: BoxDecoration(
          color: GoangotaColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: GoangotaColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (val) => controller.setSearchQuery(val),
          decoration: InputDecoration(
            hintText: 'Search name, role, mobile, city...',
            hintStyle: const TextStyle(color: GoangotaColors.textTertiary, fontSize: 14),
            prefixIcon: const Icon(Icons.search, color: GoangotaColors.textSecondary, size: 20),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: GoangotaColors.textSecondary, size: 18),
                    onPressed: () {
                      _searchController.clear();
                      controller.setSearchQuery('');
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14.0),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      {'label': 'All Users', 'value': 'all'},
      {'label': 'Pending', 'value': 'pending'},
      {'label': 'Approved', 'value': 'approved'},
      {'label': 'Rejected', 'value': 'rejected'},
    ];

    return Container(
      height: 46,
      margin: const EdgeInsets.only(bottom: 4),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = controller.selectedFilter.value == filter['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(
                filter['label']!,
                style: TextStyle(
                  color: isSelected ? GoangotaColors.white : GoangotaColors.chipText,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
              selected: isSelected,
              selectedColor: GoangotaColors.primary,
              backgroundColor: GoangotaColors.chipBg,
              onSelected: (selected) {
                if (selected) {
                  controller.setFilter(filter['value']!);
                }
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(
                  color: Colors.transparent,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.people_outline_rounded,
            size: 64,
            color: GoangotaColors.textTertiary,
          ),
          const SizedBox(height: 14),
          const Text(
            'No accounts found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: GoangotaColors.text,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Try changing your filters or query.',
            style: TextStyle(
              fontSize: 13,
              color: GoangotaColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(AdminUserModel user) {
    final status = user.status?.toLowerCase() ?? 'pending';
    final role = user.role?.name.toUpperCase() ?? 'FARMER';
    final isFarmer = role == 'FARMER';

    Color statusColor;
    Color statusBg;

    if (status == 'approved' || status == 'active') {
      statusColor = GoangotaColors.primarySoftText;
      statusBg = GoangotaColors.primarySoftBg;
    } else if (status == 'rejected') {
      statusColor = GoangotaColors.redSoftText;
      statusBg = GoangotaColors.redSoftBg;
    } else {
      statusColor = GoangotaColors.amberSoftText;
      statusBg = GoangotaColors.amberSoftBg;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: GoangotaColors.border),
      ),
      color: GoangotaColors.white,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: ExpansionTile(
          title: Row(
            children: [
              // Role Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isFarmer ? GoangotaColors.tealSoftBg : GoangotaColors.chipBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  role,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isFarmer ? GoangotaColors.tealSoftText : GoangotaColors.chipText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6.0),
            child: Text(
              user.fullName,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: GoangotaColors.text,
              ),
            ),
          ),
          childrenPadding: const EdgeInsets.all(16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(color: GoangotaColors.border, height: 1),
            const SizedBox(height: 12),
            _buildDetailRow(Icons.phone_outlined, 'Mobile', user.mobile ?? 'N/A'),
            _buildDetailRow(Icons.email_outlined, 'Email', user.email ?? 'N/A'),
            _buildDetailRow(
                Icons.person_outline_rounded, 'Gender', user.gender?.toUpperCase() ?? 'N/A'),
            _buildDetailRow(
                Icons.calendar_month_outlined, 'Registered', user.createdAt != null && user.createdAt!.length >= 10 ? user.createdAt!.substring(0, 10) : 'N/A'),
            _buildDetailRow(
                Icons.verified_outlined, 'KYC Status', user.isVerified == true ? 'Verified' : 'Pending Verification'),

            // Farmer Profile Details
            if (isFarmer && user.farmer != null) ...[
              const SizedBox(height: 12),
              const Text(
                'Farmer Profile Details',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: GoangotaColors.primarySoftText,
                ),
              ),
              const SizedBox(height: 6),
              _buildDetailRow(Icons.history_toggle_off, 'Experience',
                  '${user.farmer?.experienceYears ?? 0} Years'),
              _buildDetailRow(
                  Icons.agriculture_outlined, 'Farm Type', user.farmer?.farmType ?? 'N/A'),
              _buildDetailRow(
                  Icons.badge_outlined, 'Aadhaar ID', user.farmer?.adharId ?? 'N/A'),
              _buildDetailRow(
                  Icons.pin_drop_outlined, 'Address', user.farmer?.address ?? 'N/A'),
              _buildDetailRow(
                  Icons.assignment_turned_in_outlined, 'Farmer Status', user.farmer?.status?.toUpperCase() ?? 'N/A'),
            ],

            // FPC Profile Details
            if (!isFarmer && user.fpc != null) ...[
              const SizedBox(height: 12),
              const Text(
                'FPC Corporate Details',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: GoangotaColors.textSecondary,
                ),
              ),
              const SizedBox(height: 6),
              _buildDetailRow(Icons.corporate_fare_outlined, 'Company Name',
                  user.fpc?.companyName ?? 'N/A'),
              _buildDetailRow(Icons.receipt_long_outlined, 'GST Number',
                  user.fpc?.gstNumber ?? 'N/A'),
              _buildDetailRow(Icons.account_box_outlined, 'Contact Person',
                  user.fpc?.contactPerson ?? 'N/A'),
              _buildDetailRow(Icons.map_outlined, 'Operating Regions',
                  user.fpc?.operatingRegions ?? 'N/A'),
              _buildDetailRow(Icons.assignment_turned_in_outlined, 'FPC Status',
                  user.fpc?.approvalStatus?.toUpperCase() ?? 'N/A'),
            ],

            // Action Buttons for Pending Users
            if (status == 'pending') ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: GoangotaColors.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          controller.updateUserStatus(user.id, 'approved');
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check, color: GoangotaColors.white, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Approve',
                              style: TextStyle(
                                color: GoangotaColors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: GoangotaColors.redSoftText),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          controller.updateUserStatus(user.id, 'rejected');
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.close, color: GoangotaColors.redSoftText, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Reject',
                              style: TextStyle(
                                color: GoangotaColors.redSoftText,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: GoangotaColors.textTertiary),
          const SizedBox(width: 8),
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 13,
                color: GoangotaColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                color: GoangotaColors.text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Confirm Log Out'),
        content: const Text('Are you sure you want to log out from Admin panel?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(context);
              AppStateService.to().clearLogin();
            },
            child: const Text('Log Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
