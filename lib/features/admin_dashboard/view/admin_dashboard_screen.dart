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
      bottomNavigationBar: Obx(() {
        final currentIdx = controller.selectedTabIndex.value;
        return BottomNavigationBar(
          currentIndex: _getBottomNavIndex(currentIdx),
          onTap: (idx) {
            if (idx == 0) controller.selectedTabIndex.value = 0; // Dashboard
            if (idx == 1) controller.selectedTabIndex.value = 2; // Users / Farmer Mgmt
            if (idx == 2) controller.selectedTabIndex.value = 4; // Trades Mgmt
            if (idx == 3) controller.selectedTabIndex.value = 8; // Reports
            if (idx == 4) controller.selectedTabIndex.value = 10; // Settings / More
          },
          type: BottomNavigationBarType.fixed,
          selectedItemColor: GoangotaColors.primary,
          unselectedItemColor: Colors.grey.shade600,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people),
              label: 'Users',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined),
              activeIcon: Icon(Icons.storefront),
              label: 'Trades',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assessment_outlined),
              activeIcon: Icon(Icons.assessment),
              label: 'Reports',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.more_horiz_outlined),
              activeIcon: Icon(Icons.more_horiz),
              label: 'More',
            ),
          ],
        );
      }),
    );
  }

<<<<<<< HEAD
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
=======
  String _getAppBarTitle(int index) {
    switch (index) {
      case 0:
        return 'Admin Panel';
      case 1:
        return 'Pending Requests';
      case 2:
        return 'Farmer Management';
      case 3:
        return 'FPC Management';
      case 4:
        return 'Trade Management';
      case 5:
        return 'Marketplace Products';
      case 6:
        return 'Orders';
      case 7:
        return 'Wallet Management';
      case 8:
        return 'Reports';
      case 9:
        return 'Send Notification';
      case 10:
        return 'Settings';
      case 11:
        return 'Audit Logs';
      default:
        return 'Admin Panel';
>>>>>>> c8918aeadac40fa982e5ed4db4210e1b968ca8b3
    }
  }

  int _getBottomNavIndex(int currentTab) {
    if (currentTab == 0) return 0;
    if (currentTab == 1 || currentTab == 2 || currentTab == 3) return 1;
    if (currentTab == 4 || currentTab == 5 || currentTab == 6) return 2;
    if (currentTab == 7 || currentTab == 8) return 3;
    return 4;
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
