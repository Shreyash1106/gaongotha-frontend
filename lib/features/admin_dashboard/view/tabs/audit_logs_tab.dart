import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mw_clothing_app/shared/theme/app_colors.dart';
import 'package:mw_clothing_app/features/admin_dashboard/controller/admin_dashboard_controller.dart';
import 'package:mw_clothing_app/features/admin_dashboard/model/admin_models.dart';

class AuditLogsTab extends StatefulWidget {
  final AdminDashboardController controller;

  const AuditLogsTab({super.key, required this.controller});

  @override
  State<AuditLogsTab> createState() => _AuditLogsTabState();
}

class _AuditLogsTabState extends State<AuditLogsTab> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.controller.fetchAuditLogs();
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
        // Search Bar
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => widget.controller.auditSearchQuery.value = val,
              decoration: const InputDecoration(
                hintText: 'Search by user or action',
                hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),

        // Audit Logs List
        Expanded(
          child: Obx(() {
            final query = widget.controller.auditSearchQuery.value.trim().toLowerCase();
            final list = widget.controller.auditLogs.where((log) {
              return log.adminName.toLowerCase().contains(query) ||
                  log.actionDescription.toLowerCase().contains(query);
            }).toList();

            if (list.isEmpty) {
              return Center(
                child: Text(
                  'No audit logs found',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              );
            }

            return RefreshIndicator(
              color: GoangotaColors.primary,
              onRefresh: () async {
                widget.controller.fetchAuditLogs();
              },
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final log = list[index];
                  return _buildAuditLogCard(log);
                },
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildAuditLogCard(AuditLogModel log) {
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
            radius: 20,
            backgroundColor: GoangotaColors.primary.withOpacity(0.1),
            child: const Icon(Icons.history_outlined, color: GoangotaColors.primary, size: 20),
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
                      log.adminName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: GoangotaColors.text,
                      ),
                    ),
                    Text(
                      log.dateTime,
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  log.actionDescription,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
