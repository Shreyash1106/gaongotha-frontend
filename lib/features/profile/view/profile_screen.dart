import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/extension/string_extension.dart';

import '../../../utils/widgets/parent_bg_widget.dart';
import '../../../utils/widgets/app_network_image.dart';
import '../controller/profile_controller.dart';
import '../widget/profile_shimmer.dart';
import '../../../utils/navigation/app_routes.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileController controller = Get.find<ProfileController>();

  @override
  void initState() {
    super.initState();
    controller.loadUserData();
  }

  void _showImageSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.transparent,
      builder: (_) => _ImageSourceSheet(controller: controller),
    );
  }

  void _onCancelEdit() {
    controller.cancelEditMode();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetBuilder<ProfileController>(
        id: ProfileController.editModeId,
        builder: (ctrl) {
          return ParentBgWidget(
            title: ctrl.isEditing ? 'Edit Profile' : '',
            showBackArrow: ctrl.isEditing,
            onBackPressed: ctrl.isEditing ? _onCancelEdit : null,
            child: GetBuilder<ProfileController>(
              id: ProfileController.loadingId,
              builder: (ctrlLoading) {
                if (ctrlLoading.isLoading) return const ProfileShimmerWidget();

                return ctrl.isEditing
                    ? _EditModeBody(
                        controller: ctrl,
                        onCancel: _onCancelEdit,
                        onPickImage: () => _showImageSourceSheet(context),
                      )
                    : _ViewModeBody(
                        controller: ctrl,
                        onEditTap: () => ctrl.enterEditMode(),
                        onLogout: () => ctrl.showLogoutDialog(context),
                      );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ViewModeBody extends StatelessWidget {
  const _ViewModeBody({
    required this.controller,
    required this.onEditTap,
    required this.onLogout,
  });

  final ProfileController controller;
  final VoidCallback onEditTap;
  final VoidCallback onLogout;

  static const Color _accent = AppColors.themePink;
  static const Color _iconColor = Color(0xFF475569);

  String _getInitials(String name) {
    if (name.isEmpty || name == '--') return 'U';
    final parts = name.trim().split(' ');
    if (parts.length > 1) {
      final first = parts[0].isNotEmpty ? parts[0][0] : '';
      final last = parts[1].isNotEmpty ? parts[1][0] : '';
      return "$first$last".toUpperCase();
    }
    return parts[0].isNotEmpty ? parts[0][0].toUpperCase() : 'U';
  }

  void _showLanguageBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Select Language',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('English'),
                trailing: const Icon(Icons.check, color: _accent),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                title: const Text('मराठी (Marathi)'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                title: const Text('हिंदी (Hindi)'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFeatureUnderDevelopment(BuildContext context, String feature) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFDCFCE7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.info_outline, color: _accent, size: 36),
                ),
                const SizedBox(height: 16),
                Text(
                  feature,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'This feature will be available in the next release.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Okay', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasLocal = controller.hasLocalImage;
    final bool hasNetwork = controller.hasValidNetworkImage;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header title and Settings Gear
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Profile',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 28,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Colors.black, size: 26),
                onPressed: () {
                  onLogout();
                },
              ),
            ],
          ),
          const SizedBox(height: 20),

          // User Card Row (Avatar on Left, Details on Right)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Avatar
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFDCFCE7),
                ),
                child: ClipOval(
                  child: hasLocal
                      ? (kIsWeb
                          ? Image.network(controller.localImageFile?.path ?? '', fit: BoxFit.cover)
                          : Image.file(File(controller.localImageFile?.path ?? ''), fit: BoxFit.cover))
                      : hasNetwork
                          ? AppNetworkImage(url: controller.networkProfileImage, fit: BoxFit.cover)
                          : Center(
                              child: Text(
                                _getInitials(controller.userName),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: _accent,
                                ),
                              ),
                            ),
                ),
              ),
              const SizedBox(width: 16),
              // User info details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (controller.userName.isEmpty ? 'Gaon Gotha Member' : controller.userName).capitalizeEachWord(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "${controller.email.isEmpty ? '--' : controller.email} · ${controller.contact.isEmpty ? '--' : controller.contact}",
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // KYC status badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified, color: _accent, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            controller.currentUser?.kycVerified == true ? 'KYC verified' : 'KYC pending',
                            style: const TextStyle(
                              fontSize: 12,
                              color: _accent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Stats Metrics Cards Row
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  context,
                  controller.activeTradesCount.toString(),
                  'Active trades',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  context,
                  controller.completedTradesCount.toString(),
                  'Completed',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  context,
                  controller.memberSince,
                  'Member since',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Wallet Balance Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7).withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Wallet balance',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF15803D),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${controller.walletBalanceValue.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => "${m[1]},")}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () => _showFeatureUnderDevelopment(context, 'Wallet'),
                  child: const Text(
                    'View wallet ›',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF15803D),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Options List Items
          _buildListItem(
            context: context,
            icon: Icons.shopping_bag_outlined,
            title: 'My orders',
            onTap: () {
              if (controller.userRole == 'BUYER') {
                context.push(AuthRoutes.orderHistory);
              } else {
                _showFeatureUnderDevelopment(context, 'My orders');
              }
            },
          ),
          _buildListItem(
            context: context,
            icon: Icons.person_outline,
            title: 'Personal details',
            onTap: onEditTap,
          ),
          _buildListItem(
            context: context,
            icon: Icons.language,
            title: 'Language',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'English',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                SizedBox(width: 4),
                Icon(Icons.chevron_right, color: Colors.grey, size: 20),
              ],
            ),
            onTap: () => _showLanguageBottomSheet(context),
          ),
          _buildListItem(
            context: context,
            icon: Icons.account_balance_outlined,
            title: 'Bank accounts',
            onTap: () => _showFeatureUnderDevelopment(context, 'Bank accounts'),
          ),
          _buildListItem(
            context: context,
            icon: Icons.people_outline,
            title: 'Nominee details',
            onTap: () => _showFeatureUnderDevelopment(context, 'Nominee details'),
          ),
          _buildListItem(
            context: context,
            icon: Icons.assignment_outlined,
            title: 'KYC & documents',
            onTap: () => _showFeatureUnderDevelopment(context, 'KYC & documents'),
          ),
          _buildListItem(
            context: context,
            icon: Icons.notifications_none_outlined,
            title: 'Notifications',
            onTap: () => context.push(AuthRoutes.notification),
          ),
          _buildListItem(
            context: context,
            icon: Icons.help_outline,
            title: 'Help & support',
            onTap: () => _showFeatureUnderDevelopment(context, 'Help & support'),
          ),
          _buildListItem(
            context: context,
            icon: Icons.description_outlined,
            title: 'Terms & privacy',
            onTap: () => _showFeatureUnderDevelopment(context, 'Terms & privacy'),
          ),
          _buildListItem(
            context: context,
            icon: Icons.logout,
            title: 'Log out',
            iconColor: Colors.red,
            textColor: Colors.red,
            showChevron: false,
            onTap: onLogout,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildListItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
    Widget? trailing,
    bool showChevron = true,
  }) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: iconColor ?? _iconColor, size: 24),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: textColor ?? Colors.black,
            ),
          ),
          trailing: trailing ?? (showChevron ? const Icon(Icons.chevron_right, color: Colors.grey, size: 20) : null),
          onTap: onTap,
        ),
        const Divider(height: 1, color: Color(0xFFF1F5F9)),
      ],
    );
  }
}

class _EditModeBody extends StatelessWidget {
  const _EditModeBody({
    required this.controller,
    required this.onCancel,
    required this.onPickImage,
  });

  final ProfileController controller;
  final VoidCallback onCancel;
  final VoidCallback onPickImage;

  static const Color _accent = AppColors.themePink;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller.editFormKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: GetBuilder<ProfileController>(
                id: ProfileController.profileHeaderId,
                builder: (ctrl) => Column(
                  children: [
                    _EditAvatarPicker(
                      controller: ctrl,
                      accent: _accent,
                      onPickImage: onPickImage,
                    ),
                    if (!ctrl.hasLocalImage && ctrl.profileImage.isEmpty) ...[
                      6.height,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 13,
                            color: AppColors.validationRed,
                          ),
                          4.width,
                          Text(
                            'Profile photo is required',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontSize: 12,
                                  color: AppColors.validationRed,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            28.height,

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _EditField(
                    icon: Icons.person_outline,
                    label: 'First Name',
                    controller: controller.editFirstNameController,
                    hintText: 'Enter first name',
                    accent: _accent,
                    validator: (v) => v == null || v.trim().isEmpty ? 'First name is required' : null,
                  ),

                  20.height,

                  _EditField(
                    icon: Icons.person_outline,
                    label: 'Middle Name',
                    controller: controller.editMiddleNameController,
                    hintText: 'Enter middle name (optional)',
                    accent: _accent,
                    isRequired: false,
                  ),

                  20.height,

                  _EditField(
                    icon: Icons.person_outline,
                    label: 'Last Name',
                    controller: controller.editLastNameController,
                    hintText: 'Enter last name',
                    accent: _accent,
                    validator: (v) => v == null || v.trim().isEmpty ? 'Last name is required' : null,
                  ),

                  20.height,

                  _EditField(
                    icon: Icons.phone_outlined,
                    label: 'Mobile Number',
                    controller: controller.editMobileController,
                    hintText: 'Enter mobile number',
                    accent: _accent,
                    keyboardType: TextInputType.phone,
                    validator: (v) => v == null || v.trim().isEmpty ? 'Mobile number is required' : null,
                  ),

                  20.height,

                  _EditField(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    controller: controller.editEmailController,
                    hintText: 'Enter email address',
                    accent: _accent,
                    keyboardType: TextInputType.emailAddress,
                    isRequired: false,
                    readOnly: true,
                  ),

                  if (controller.userRole == 'FPC') ...[
                    20.height,
                    _EditField(
                      icon: Icons.business_outlined,
                      label: 'Company Name',
                      controller: controller.editCompanyController,
                      hintText: 'Enter company name',
                      accent: _accent,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.assignment_outlined,
                      label: 'Registration Number',
                      controller: controller.editRegNoController,
                      hintText: 'Enter registration number',
                      accent: _accent,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.receipt_long_outlined,
                      label: 'GST Number',
                      controller: controller.editGstNoController,
                      hintText: 'Enter GST number',
                      accent: _accent,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.badge_outlined,
                      label: 'Contact Person',
                      controller: controller.editContactPersonController,
                      hintText: 'Enter contact person name',
                      accent: _accent,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.phone_android_outlined,
                      label: 'Contact Number',
                      controller: controller.editContactPhoneController,
                      hintText: 'Enter contact number',
                      accent: _accent,
                      keyboardType: TextInputType.phone,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.map_outlined,
                      label: 'Operating State',
                      controller: controller.editOperatingStateController,
                      hintText: 'Enter operating state',
                      accent: _accent,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.location_on_outlined,
                      label: 'Office Address',
                      controller: controller.editAddressController,
                      hintText: 'Enter office address',
                      accent: _accent,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.calendar_today_outlined,
                      label: 'Incorporation Date (YYYY-MM-DD)',
                      controller: controller.editDobController,
                      hintText: 'Enter incorporation date (e.g. 1978-12-10)',
                      accent: _accent,
                      isRequired: false,
                    ),
                  ] else if (controller.userRole == 'FARMER') ...[
                    20.height,
                    _EditField(
                      icon: Icons.work_outline,
                      label: 'Experience Years',
                      controller: controller.editExpYearsController,
                      hintText: 'Enter experience years',
                      accent: _accent,
                      keyboardType: TextInputType.number,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.category_outlined,
                      label: 'Farm Type',
                      controller: controller.editFarmTypeController,
                      hintText: 'Enter farm type (e.g. Organic Fruits)',
                      accent: _accent,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.location_on_outlined,
                      label: 'Address',
                      controller: controller.editAddressController,
                      hintText: 'Enter address',
                      accent: _accent,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.card_membership_outlined,
                      label: 'Aadhaar ID',
                      controller: controller.editAdharIdController,
                      hintText: 'Enter Aadhaar number',
                      accent: _accent,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.calendar_today_outlined,
                      label: 'Date of Birth (YYYY-MM-DD)',
                      controller: controller.editDobController,
                      hintText: 'Enter date of birth (e.g. 1985-08-20)',
                      accent: _accent,
                      isRequired: false,
                    ),
                  ] else if (controller.userRole == 'BUYER') ...[
                    20.height,
                    _EditField(
                      icon: Icons.calendar_today_outlined,
                      label: 'Date of Birth (YYYY-MM-DD)',
                      controller: controller.editDobController,
                      hintText: 'Enter date of birth (e.g. 1990-05-15)',
                      accent: _accent,
                      isRequired: false,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.face_outlined,
                      label: 'Gender',
                      controller: controller.editGenderController,
                      hintText: 'Enter gender',
                      accent: _accent,
                      isRequired: false,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.work_outline,
                      label: 'Occupation',
                      controller: controller.editOccupationController,
                      hintText: 'Enter occupation (e.g. Trader)',
                      accent: _accent,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.card_membership_outlined,
                      label: 'Aadhaar Number',
                      controller: controller.editAdharIdController,
                      hintText: 'Enter Aadhaar number',
                      accent: _accent,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.credit_card_outlined,
                      label: 'PAN Number',
                      controller: controller.editPanNoController,
                      hintText: 'Enter PAN number',
                      accent: _accent,
                    ),
                    20.height,
                    _EditField(
                      icon: Icons.location_on_outlined,
                      label: 'Address',
                      controller: controller.editAddressController,
                      hintText: 'Enter address',
                      accent: _accent,
                    ),
                  ] else ...[
                    20.height,
                    _EditField(
                      icon: Icons.location_on_outlined,
                      label: 'Address',
                      controller: controller.editAddressController,
                      hintText: 'Enter your address',
                      accent: _accent,
                    ),
                  ]
                ],
              ),
            ),

            24.height,

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.black87,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(
                        color: AppColors.lightGreyColor,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black87,
                      ),
                    ),
                  ),
                ),

                12.width,

                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: controller.updateProfileLocally,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _accent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                      shadowColor: _accent.withValues(alpha: 0.4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline, size: 18),
                        6.width,
                        Text(
                          'Update Profile',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontSize: 15,
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EditAvatarPicker extends StatelessWidget {
  const _EditAvatarPicker({
    required this.controller,
    required this.accent,
    required this.onPickImage,
  });

  final ProfileController controller;
  final Color accent;
  final VoidCallback onPickImage;

  @override
  Widget build(BuildContext context) {
    final bool hasLocal = controller.hasLocalImage;
    final bool hasNetwork = controller.hasValidNetworkImage;
    final bool hasAnyImage = controller.hasValidImage;

    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            GestureDetector(
              onTap: onPickImage,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lightGreyColor,
                  border: Border.all(
                    color: accent.withValues(alpha: 0.4),
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.15),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                  image: hasLocal
                      ? (kIsWeb
                          ? DecorationImage(
                              image: NetworkImage(controller.localImageFile?.path ?? ''),
                              fit: BoxFit.cover,
                            )
                          : DecorationImage(
                              image: FileImage(
                                File(controller.localImageFile?.path ?? ''),
                              ),
                              fit: BoxFit.cover,
                            ))
                      : hasNetwork
                      ? DecorationImage(
                          image: NetworkImage(controller.networkProfileImage),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: (!hasLocal && !hasNetwork)
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person,
                            size: 50,
                            color: AppColors.textGreyColor,
                          ),
                        ],
                      )
                    : null,
              ),
            ),

            GestureDetector(
              onTap: onPickImage,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.5),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(Icons.camera_alt, size: 17, color: AppColors.white),
              ),
            ),
          ],
        ),

        12.height,

        if (!hasAnyImage)
          GestureDetector(
            onTap: onPickImage,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: accent.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_a_photo_outlined, size: 15, color: accent),
                  6.width,
                  Text(
                    'Add Photo',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: accent,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _EditField extends StatelessWidget {
  const _EditField({
    required this.icon,
    required this.label,
    required this.controller,
    required this.hintText,
    required this.accent,
    this.keyboardType,
    this.validator,
    this.isRequired = true,
    this.readOnly = false,
  });

  final IconData icon;
  final String label;
  final TextEditingController controller;
  final String hintText;
  final Color accent;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final bool isRequired;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: accent),
            6.width,
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.black87,
              ),
            ),
            if (isRequired) ...[
              4.width,
              Text(
                '*',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.validationRed,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),

        8.height,

        TextFormField(
          controller: controller,
          keyboardType: keyboardType ?? TextInputType.text,
          validator: validator,
          readOnly: readOnly,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: readOnly ? AppColors.darkTextColor : AppColors.black87,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textGreyColor,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
            filled: true,
            fillColor: readOnly
                ? const Color(0xFFF0F0F0)
                : const Color(0xFFFAFAFA),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.lightGreyColor,
                width: 1.5,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: readOnly
                    ? AppColors.lightGreyColor
                    : AppColors.lightGreyColor,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: readOnly ? AppColors.lightGreyColor : accent,
                width: readOnly ? 1.5 : 1.8,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.validationRed,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.validationRed,
                width: 1.8,
              ),
            ),
            errorStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 11,
              color: AppColors.validationRed,
            ),
          ),
        ),
      ],
    );
  }
}

class _ImageSourceSheet extends StatelessWidget {
  const _ImageSourceSheet({required this.controller});

  final ProfileController controller;

  static const Color _accent = AppColors.themePink;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.lightGreyColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Select Photo',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black87,
                ),
              ),
            ),

            Divider(height: 1, color: AppColors.invoiceCardBorderColor),

            _SheetOption(
              icon: Icons.photo_library_outlined,
              label: 'Choose from Gallery',
              accent: _accent,
              onTap: () {
                Navigator.pop(context);
                controller.pickImageFromGallery();
              },
            ),

            Divider(
              height: 1,
              color: AppColors.invoiceCardBorderColor,
              indent: 56,
            ),

            _SheetOption(
              icon: Icons.camera_alt_outlined,
              label: 'Take a Photo',
              accent: _accent,
              onTap: () {
                Navigator.pop(context);
                controller.pickImageFromCamera();
              },
            ),

            Divider(height: 1, color: AppColors.invoiceCardBorderColor),

            if (controller.hasValidImage) ...[
              _SheetOption(
                icon: Icons.delete_outline,
                label: 'Remove Photo',
                accent: AppColors.validationRed,
                onTap: () {
                  Navigator.pop(context);
                  controller.removeLocalImage();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: accent, size: 20),
            ),
            16.width,
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
