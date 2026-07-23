import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/extensions/context_extension.dart';
import '../controller/explore_controller.dart';
import '../widget/explore_trade_card.dart';
import '../widget/explore_farmer_card.dart';
import '../widget/explore_fpc_card.dart';
import '../widget/explore_skeleton.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  late ExploreController _ctrl;
  final TextEditingController _searchCtrl = TextEditingController();

  static const _tabs = ['Trades', 'Farmer partners', 'FPCs'];

  List<String> _localizedTabs(BuildContext context) => [
    context.l10n.exploreTabTrades,
    context.l10n.exploreTabFarmerPartners,
    context.l10n.exploreTabFpcs,
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = Get.isRegistered<ExploreController>()
        ? Get.find<ExploreController>()
        : Get.put(ExploreController(), permanent: true);
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
    _tabCtrl.addListener(() {
      if (!_tabCtrl.indexIsChanging) {
        _ctrl.selectedTabIndex.value = _tabCtrl.index;
      }
    });
    _searchCtrl.addListener(() {
      _ctrl.searchQuery.value = _searchCtrl.text;
      _ctrl.update(); // live search — rebuild immediately on every keystroke
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            _buildTabBar(),
            Expanded(
              child: RefreshIndicator(
                color: const Color(0xFF10B981),
                onRefresh: _ctrl.refreshAll,
                child: TabBarView(
                  controller: _tabCtrl,
                  children: [
                    _buildTradesTab(),
                    _buildFarmersTab(),
                    _buildFpcsTab(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      color: Colors.white,
      child: Text(
        context.l10n.exploreTitle,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: Color(0xFF111827),
          letterSpacing: -0.3,
        ),
      ),
    );
  }

  // ── Tab Bar ─────────────────────────────────────────
  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: TabBar(
          controller: _tabCtrl,
          indicator: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 1)),
            ],
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelColor: const Color(0xFF111827),
          unselectedLabelColor: const Color(0xFF6B7280),
          labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          tabs: _localizedTabs(context).map((t) => Tab(text: t)).toList(),
        ),
      ),
    );
  }

  // ── TRADES TAB ────────────────────────────────────────
  Widget _buildTradesTab() {
    return GetBuilder<ExploreController>(
      builder: (ctrl) {
        final isLoading = ctrl.isLoadingTrades.value;
        final trades = ctrl.filteredTrades;

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildSearchBar()),
            SliverToBoxAdapter(child: _buildCategoryChips(ctrl)),
            SliverToBoxAdapter(child: _buildTradeFilterRow(ctrl)),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
            if (isLoading)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const ExploreTradeCardSkeleton(),
                    childCount: 5,
                  ),
                ),
              )
            else if (trades.isEmpty)
              SliverFillRemaining(
                child: _buildEmptyState(context.l10n.noTradesFound, Icons.swap_horiz_rounded),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => ExploreTradeCard(trade: trades[i], ctrl: ctrl),
                    childCount: trades.length,
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        );
      },
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: const [
            BoxShadow(color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: TextField(
          controller: _searchCtrl,
          style: const TextStyle(fontSize: 14, color: Color(0xFF111827)),
          decoration: const InputDecoration(
            hintText: 'Search trades, categories',
            hintStyle: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
            prefixIcon: Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChips(ExploreController ctrl) {
    final cats = ctrl.categories;
    final selectedId = ctrl.selectedCategoryId.value;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          _categoryChip('All', 'all', selectedId),
          ...cats.map((c) => _categoryChip(c.name, c.id, selectedId)),
        ],
      ),
    );
  }

  Widget _categoryChip(String label, String id, String selectedId) {
    final isSelected = selectedId == id;
    return GestureDetector(
      onTap: () {
        _ctrl.selectedCategoryId.value = id;
        _ctrl.update();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF10B981) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
          ),
          boxShadow: isSelected
              ? [const BoxShadow(color: Color(0x2010B981), blurRadius: 6, offset: Offset(0, 2))]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildTradeFilterRow(ExploreController ctrl) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _filterDropdown(
              icon: Icons.location_on_outlined,
              label: 'Location: ${ctrl.selectedLocation.value}',
              options: const ['Any', 'Maharashtra', 'Tamil Nadu', 'Gujarat', 'Karnataka', 'Andhra Pradesh'],
              value: ctrl.selectedLocation.value,
              onChanged: (v) {
                ctrl.selectedLocation.value = v!;
                ctrl.update();
              },
            ),
            const SizedBox(width: 8),
            _filterDropdown(
              icon: Icons.sort_rounded,
              label: 'Sort: ${ctrl.selectedSort.value}',
              options: const ['Newest', 'Oldest', 'Price'],
              value: ctrl.selectedSort.value,
              onChanged: (v) {
                ctrl.selectedSort.value = v!;
                ctrl.update();
              },
            ),
            const SizedBox(width: 8),
            _filterDropdown(
              icon: Icons.warning_amber_outlined,
              label: 'Risk: ${ctrl.selectedRisk.value}',
              options: const ['Any', 'Low', 'Medium', 'High'],
              value: ctrl.selectedRisk.value,
              onChanged: (v) {
                ctrl.selectedRisk.value = v!;
                ctrl.update();
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── FARMERS TAB ───────────────────────────────────────
  Widget _buildFarmersTab() {
    return GetBuilder<ExploreController>(
      builder: (ctrl) {
        final isLoading = ctrl.isLoadingFarmers.value;
        final farmers = ctrl.filteredFarmers;

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildPeopleFilterRow(ctrl, isFarmer: true)),
            const SliverToBoxAdapter(child: SizedBox(height: 4)),
            if (isLoading)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const ExplorePeopleCardSkeleton(),
                    childCount: 6,
                  ),
                ),
              )
            else if (farmers.isEmpty)
              SliverFillRemaining(
                child: _buildEmptyState(context.l10n.noFarmerPartnersFound, Icons.person_outline),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => ExploreFarmerCard(farmer: farmers[i]),
                    childCount: farmers.length,
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        );
      },
    );
  }

  // ── FPCs TAB ──────────────────────────────────────────
  Widget _buildFpcsTab() {
    return GetBuilder<ExploreController>(
      builder: (ctrl) {
        final isLoading = ctrl.isLoadingFpcs.value;
        final fpcs = ctrl.filteredFpcs;

        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildPeopleFilterRow(ctrl, isFarmer: false)),
            const SliverToBoxAdapter(child: SizedBox(height: 4)),
            if (isLoading)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, __) => const ExplorePeopleCardSkeleton(),
                    childCount: 6,
                  ),
                ),
              )
            else if (fpcs.isEmpty)
              SliverFillRemaining(
                child: _buildEmptyState(context.l10n.noFpcPartnersFound, Icons.business_outlined),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => ExploreFpcCard(fpc: fpcs[i]),
                    childCount: fpcs.length,
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        );
      },
    );
  }

  Widget _buildPeopleFilterRow(ExploreController ctrl, {required bool isFarmer}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _filterDropdown(
              icon: Icons.location_on_outlined,
              label: 'Location: Any',
              options: const ['Any', 'Maharashtra', 'Tamil Nadu', 'Gujarat', 'Karnataka'],
              value: 'Any',
              onChanged: (v) {},
            ),
            const SizedBox(width: 8),
            _filterDropdown(
              icon: Icons.star_outlined,
              label: 'Rating: Any',
              options: const ['Any', '≥ 4.0', '≥ 4.5', '≥ 4.8'],
              value: 'Any',
              onChanged: (v) {},
            ),
            const SizedBox(width: 8),
            _filterDropdown(
              icon: Icons.label_outline,
              label: 'Tags',
              options: const ['Any', 'Poultry', 'Dairy', 'Crop', 'Fisheries'],
              value: 'Any',
              onChanged: (v) {},
            ),
          ],
        ),
      ),
    );
  }

  // ── Shared Widgets ─────────────────────────────────────
  Widget _filterDropdown({
    required IconData icon,
    required String label,
    required List<String> options,
    required String value,
    required ValueChanged<String?> onChanged,
  }) {
    return GestureDetector(
      onTap: () => _showFilterSheet(label, options, value, onChanged),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: const Color(0xFF6B7280)),
            const SizedBox(width: 5),
            Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF374151), fontWeight: FontWeight.w500)),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: Color(0xFF9CA3AF)),
          ],
        ),
      ),
    );
  }

  void _showFilterSheet(String title, List<String> options, String current, ValueChanged<String?> onChanged) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36, height: 4,
                decoration: BoxDecoration(color: const Color(0xFFD1D5DB), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title.split(':').first,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
            ),
            const SizedBox(height: 12),
            ...options.map((opt) => ListTile(
              dense: true,
              title: Text(opt, style: const TextStyle(fontSize: 14, color: Color(0xFF374151))),
              trailing: opt == current
                  ? const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 20)
                  : null,
              onTap: () {
                onChanged(opt);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Icon(icon, size: 38, color: const Color(0xFF10B981)),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.pullToRefresh,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
            ),
          ],
        ),
      ),
    );
  }
}
