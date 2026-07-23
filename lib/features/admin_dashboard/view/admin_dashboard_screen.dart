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
        leading: Obx(() {
          final isSubTab = controller.selectedTabIndex.value != 0;
          if (isSubTab) {
            return IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                controller.selectedTabIndex.value = 0; // Go back to Admin Panel home tab
              },
            );
          }
          if (Navigator.canPop(context)) {
            return IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                Navigator.maybePop(context);
              },
            );
          }
          return const SizedBox.shrink();
        }),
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
        final bottomNavIdx = _getBottomNavIndex(currentIdx);
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
            boxShadow: [
              BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -2)),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: bottomNavIdx >= 5 ? 0 : bottomNavIdx,
            onTap: (idx) {
              if (idx == 0) controller.selectedTabIndex.value = 0; // Dashboard
              if (idx == 1) controller.selectedTabIndex.value = 2; // Users / Farmer Mgmt
              if (idx == 2) controller.selectedTabIndex.value = 4; // Trades Mgmt
              if (idx == 3) controller.selectedTabIndex.value = 8; // Reports
              if (idx == 4) controller.selectedTabIndex.value = 10; // Settings / More
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: GoangotaColors.primary,
            unselectedItemColor: const Color(0xFF9CA3AF),
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.grid_view_outlined),
                activeIcon: Icon(Icons.grid_view_rounded),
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
                icon: Icon(Icons.bar_chart_outlined),
                activeIcon: Icon(Icons.bar_chart),
                label: 'Reports',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.more_horiz_outlined),
                activeIcon: Icon(Icons.more_horiz),
                label: 'More',
              ),
            ],
          ),
        );
      }),
    );
  }

  int _getBottomNavIndex(int currentTab) {
    if (currentTab == 0) return 0;
    if (currentTab == 1 || currentTab == 2 || currentTab == 3) return 1;
    if (currentTab == 4 || currentTab == 5 || currentTab == 6) return 2;
    if (currentTab == 7 || currentTab == 8) return 3;
    return 4;
  }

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
    }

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
