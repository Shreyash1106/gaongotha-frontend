import 'package:flutter/material.dart';
import 'package:mw_clothing_app/shared/theme/app_colors.dart';
import 'package:mw_clothing_app/features/admin_dashboard/controller/admin_dashboard_controller.dart';

class SendNotificationTab extends StatefulWidget {
  final AdminDashboardController controller;

  const SendNotificationTab({super.key, required this.controller});

  @override
  State<SendNotificationTab> createState() => _SendNotificationTabState();
}

class _SendNotificationTabState extends State<SendNotificationTab> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  String _sendToOption = 'all'; // 'all', 'buyers', 'farmers', 'fpc'
  bool _isSendNow = true;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Title',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: GoangotaColors.text),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              hintText: 'Enter notification title',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'Message',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: GoangotaColors.text),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _messageController,
            maxLines: 4,
            maxLength: 500,
            decoration: InputDecoration(
              hintText: 'Enter your message here...',
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'Send To',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: GoangotaColors.text),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  title: const Text('All Users', style: TextStyle(fontSize: 13)),
                  value: 'all',
                  groupValue: _sendToOption,
                  activeColor: GoangotaColors.primary,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (val) => setState(() => _sendToOption = val!),
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  title: const Text('Buyers', style: TextStyle(fontSize: 13)),
                  value: 'buyers',
                  groupValue: _sendToOption,
                  activeColor: GoangotaColors.primary,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (val) => setState(() => _sendToOption = val!),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  title: const Text('Farmers', style: TextStyle(fontSize: 13)),
                  value: 'farmers',
                  groupValue: _sendToOption,
                  activeColor: GoangotaColors.primary,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (val) => setState(() => _sendToOption = val!),
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  title: const Text('FPC', style: TextStyle(fontSize: 13)),
                  value: 'fpc',
                  groupValue: _sendToOption,
                  activeColor: GoangotaColors.primary,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (val) => setState(() => _sendToOption = val!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('Send Now', style: TextStyle(fontSize: 13)),
                  value: true,
                  groupValue: _isSendNow,
                  activeColor: GoangotaColors.primary,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (val) => setState(() => _isSendNow = val!),
                ),
              ),
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('Schedule', style: TextStyle(fontSize: 13)),
                  value: false,
                  groupValue: _isSendNow,
                  activeColor: GoangotaColors.primary,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (val) => setState(() => _isSendNow = val!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                final title = _titleController.text.trim();
                final message = _messageController.text.trim();

                if (title.isEmpty || message.isEmpty) return;

                widget.controller.sendNotification(
                  title: title,
                  message: message,
                  targetAudience: _sendToOption.toUpperCase(),
                  isNow: _isSendNow,
                );

                _titleController.clear();
                _messageController.clear();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: GoangotaColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Send Notification',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
