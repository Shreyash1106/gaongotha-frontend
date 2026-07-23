import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../core/extensions/context_extension.dart';
import '../../dashboard_fpc/view/fpc_dashboard_screen.dart';
import '../../dashboard_farmer_partner/view/farmer_partner_dashboard_screen.dart';
import '../../marketplace/view/marketplace_screen.dart';
import 'buyer_home_trades_screen.dart';
import '../../trades/view/my_trades_screen.dart';
import '../../explore/view/explore_screen.dart';
import '../../profile/view/profile_screen.dart';
import '../controller/home_controller.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/widgets/exit_confirmation_wrapper.dart';

class BuyerMainShellScreen extends StatefulWidget {
  const BuyerMainShellScreen({super.key});

  @override
  State<BuyerMainShellScreen> createState() => _BuyerMainShellScreenState();
}

class _BuyerMainShellScreenState extends State<BuyerMainShellScreen> {
  int _currentIndex = 0;

  Widget _buildHomeTab() {
    return GetBuilder<HomeController>(
      init: Get.isRegistered<HomeController>() ? Get.find<HomeController>() : HomeController(),
      builder: (controller) {
        return Obx(() {
          final role = controller.activeRole.value.toLowerCase();
          final storage = GetStorage();
          final userType = (storage.read(LocalStorageKeyStrings.userType) ?? storage.read('userType') ?? role).toString().toLowerCase();
          final roleName = (storage.read('role_name') ?? storage.read('roleName') ?? role).toString().toLowerCase();
          final roleId = (storage.read('role_id') ?? storage.read(LocalStorageKeyStrings.roleId) ?? role).toString().toLowerCase();

          if (userType == 'fpc' ||
              roleName == 'fpc' ||
              role == 'fpc' ||
              roleId == '7bbdd707-8b38-45cf-bf9e-4742a92e30f1') {
            return const FpcDashboardScreen();
          } else if (userType == 'farmer' ||
              userType == 'farmer_partner' ||
              roleName == 'farmer' ||
              roleName == 'farmer_partner' ||
              role == 'farmer' ||
              role == 'farmer_partner' ||
              roleId == '3a3e8b9d-a6c7-47ee-922d-9a28268fcc6d' ||
              roleId == '1edb172b-5248-4720-b60c-d39c74ec3b56') {
            return const FarmerPartnerDashboardScreen();
          } else {
            return const BuyerHomeTradesScreen();
          }
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final children = [
      _buildHomeTab(),
      const ExploreScreen(),
      const MarketplaceScreen(),
      const MyTradesScreen(),
      const ProfileScreen(),
    ];

    final navItems = [
      BottomNavigationBarItem(
        icon: const Icon(Icons.home_outlined),
        activeIcon: const Icon(Icons.home),
        label: context.l10n.navHome,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.search),
        activeIcon: const Icon(Icons.search),
        label: context.l10n.navExplore,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.shopping_bag_outlined),
        activeIcon: const Icon(Icons.shopping_bag),
        label: context.l10n.navMarket,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.receipt_long_outlined),
        activeIcon: const Icon(Icons.receipt_long),
        label: context.l10n.navContracts,
      ),
      BottomNavigationBarItem(
        icon: const Icon(Icons.person_outline),
        activeIcon: const Icon(Icons.person),
        label: context.l10n.navProfile,
      ),
    ];

    if (_currentIndex >= children.length) {
      _currentIndex = 0;
    }

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (_currentIndex != 0) {
          setState(() {
            _currentIndex = 0;
          });
        }
      },
      child: _currentIndex == 0
          ? ExitConfirmationWrapper(
              child: _buildScaffold(children, navItems),
            )
          : _buildScaffold(children, navItems),
    );
  }

  Widget _buildScaffold(List<Widget> children, List<BottomNavigationBarItem> navItems) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: children,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
          boxShadow: [
            BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, -2)),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF10B981),
          unselectedItemColor: const Color(0xFF9CA3AF),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
          elevation: 0,
          items: navItems,
        ),
      ),
    );
  }
}
