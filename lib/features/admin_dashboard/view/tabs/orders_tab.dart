import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mw_clothing_app/shared/theme/app_colors.dart';
import 'package:mw_clothing_app/features/admin_dashboard/controller/admin_dashboard_controller.dart';
import 'package:mw_clothing_app/features/admin_dashboard/model/admin_models.dart';

class OrdersTab extends StatefulWidget {
  final AdminDashboardController controller;

  const OrdersTab({super.key, required this.controller});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.controller.fetchOrders();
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
        // Top Filter Tabs
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Obx(() {
            final current = widget.controller.orderStatusFilter.value;
            final allOrders = widget.controller.ordersList;
            final allCount = allOrders.length;
            final pendingCount = allOrders.where((o) => o.status.toLowerCase() == 'pending').length;
            final processingCount = allOrders.where((o) => o.status.toLowerCase() == 'processing').length;

            return Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildOrderTabButton('All ($allCount)', 'all', current),
                  ),
                  Expanded(
                    child: _buildOrderTabButton('Pending ($pendingCount)', 'pending', current),
                  ),
                  Expanded(
                    child: _buildOrderTabButton('Processing ($processingCount)', 'processing', current),
                  ),
                ],
              ),
            );
          }),
        ),

        // Search Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => widget.controller.orderSearchQuery.value = val,
              decoration: const InputDecoration(
                hintText: 'Search by Order # or customer name',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Orders List
        Expanded(
          child: Obx(() {
            final filter = widget.controller.orderStatusFilter.value;
            final query = widget.controller.orderSearchQuery.value.trim().toLowerCase();

            var list = widget.controller.ordersList.toList();

            if (filter != 'all') {
              list = list.where((o) => o.status.toLowerCase() == filter).toList();
            }

            if (query.isNotEmpty) {
              list = list.where((o) {
                return o.orderNo.toLowerCase().contains(query) ||
                    o.customerName.toLowerCase().contains(query);
              }).toList();
            }

            if (list.isEmpty) {
              return Center(
                child: Text(
                  'No orders found',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              );
            }

            return RefreshIndicator(
              color: GoangotaColors.primary,
              onRefresh: () async {
                widget.controller.fetchOrders();
              },
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final order = list[index];
                  return _buildOrderCard(order);
                },
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildOrderTabButton(String label, String value, String currentValue) {
    final isSelected = currentValue == value;
    return GestureDetector(
      onTap: () => widget.controller.orderStatusFilter.value = value,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? GoangotaColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(AdminOrderModel order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: GoangotaColors.primary.withOpacity(0.1),
            child: const Icon(Icons.receipt_long, color: GoangotaColors.primary, size: 20),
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
                      'Order #${order.orderNo}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: GoangotaColors.text,
                      ),
                    ),
                    Text(
                      '₹${order.amount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: GoangotaColors.text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  order.customerName,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.dateTime,
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
