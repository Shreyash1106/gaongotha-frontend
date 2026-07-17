import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/app_colors.dart';
import '../../../utils/extension/sized_box_extension.dart';
import '../../../utils/extension/string_extension.dart';
import '../../../utils/widgets/buttons/primary_elevated_button.dart';
import '../../../utils/widgets/parent_bg_widget.dart';
import '../../../utils/misc/logger_service.dart';
import '../controller/profile_controller.dart';
import '../widget/profile_shimmer.dart';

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
      body: ParentBgWidget(
        title: 'Profile',
        showBackArrow: false,
        child: GetBuilder<ProfileController>(
          id: ProfileController.loadingId,
          builder: (ctrl) {
            if (ctrl.isLoading) return const ProfileShimmerWidget();

            return GetBuilder<ProfileController>(
              id: ProfileController.editModeId,
              builder: (ctrl) {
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
            );
          },
        ),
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
  static const Color _iconBg = Color(0xFFDCFCE7);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        children: [
          GetBuilder<ProfileController>(
            id: ProfileController.profileHeaderId,
            builder: (ctrl) =>
                _ProfileHeaderCard(controller: ctrl, accent: _accent),
          ),

          20.height,
          GetBuilder<ProfileController>(
            id: ProfileController.profileDataId,
            builder: (ctrl) =>
              _InfoCard(controller: ctrl, iconBg: _iconBg, accent: _accent),
          ),

          20.height,

          PrimaryElevatedButton(
            width: double.infinity,
            borderRadius: 12,
            height: 50,
            label: 'Edit Profile',
            prefixIcon: Icon(Icons.edit_outlined, size: 18),
            onPressed: onEditTap,
            buttonColor: _accent,
            textColor: AppColors.white,
          ),

          12.height,

          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: onLogout,
              icon: Icon(Icons.logout, size: 18),
              label: Text(
                'Logout',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.black87,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: BorderSide(color: AppColors.lightGreyColor, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.controller, required this.accent});

  final ProfileController controller;
  final Color accent;

  void _showFullImage(BuildContext context) {
    final bool hasLocal = controller.hasLocalImage;
    final bool hasNetwork = controller.hasValidNetworkImage;
    if (!hasLocal && !hasNetwork) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            alignment: Alignment.center,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.85),
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: hasLocal
                    ? (kIsWeb
                        ? Image.network(
                            controller.localImageFile?.path ?? '',
                            fit: BoxFit.contain,
                          )
                        : Image.file(
                            File(controller.localImageFile?.path ?? ''),
                            fit: BoxFit.contain,
                          ))
                    : (hasNetwork && controller.networkProfileImage.isNotEmpty)
                    ? Image.network(
                        controller.networkProfileImage,
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.white,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => const Center(
                          child: Icon(
                            Icons.broken_image,
                            color: AppColors.white,
                            size: 64,
                          ),
                        ),
                      )
                    : const Icon(Icons.person, size: 80, color: AppColors.white),
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                right: 16,
                child: SafeArea(
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.white,
                      size: 30,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasLocal = controller.hasLocalImage;
    final bool hasNetwork = controller.hasValidNetworkImage;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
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
          GestureDetector(
            onTap: () => _showFullImage(context),
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lightGreyColor,
                border: Border.all(
                  color: accent.withValues(alpha: 0.3),
                  width: 3,
                ),
              ),
              child: ClipOval(
                child: hasLocal
                    ? (kIsWeb
                        ? Image.network(
                            controller.localImageFile?.path ?? '',
                            fit: BoxFit.cover,
                          )
                        : Image.file(
                            File(controller.localImageFile?.path ?? ''),
                            fit: BoxFit.cover,
                          ))
                    : hasNetwork
                    ? Image.network(
                        controller.networkProfileImage,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          LoggerService.log('Image load failed for avatar: $error');
                          return Icon(
                            Icons.person,
                            size: 56,
                            color: AppColors.textGreyColor,
                          );
                        },
                      )
                    : Icon(Icons.person, size: 56, color: AppColors.textGreyColor),
              ),
            ),
          ),

          16.height,

          Text(
            (controller.userName.isEmpty ? 'Member' : controller.userName).capitalizeEachWord(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.black87,
            ),
          ),

          6.height,

          Text(
            controller.email.isEmpty ? '--' : controller.email,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 13,
              color: AppColors.darkTextColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSection {
  final String title;
  final IconData icon;
  final List<_FieldData> fields;
  const _ProfileSection({
    required this.title,
    required this.icon,
    required this.fields,
  });
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.controller,
    required this.iconBg,
    required this.accent,
  });

  final ProfileController controller;
  final Color iconBg;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final role = controller.userRole;
    final user = controller.currentUser;
    final List<_ProfileSection> sections = [];

    // 1. Personal Information Section (common to all)
    sections.add(_ProfileSection(
      title: 'Personal Information',
      icon: Icons.person_outline,
      fields: [
        _FieldData(Icons.person_outline, 'Username', controller.userName),
        _FieldData(Icons.email_outlined, 'Email', controller.email),
        _FieldData(Icons.phone_outlined, 'Contact No.', controller.contact),
        if (role == 'BUYER' && user?.gender != null)
          _FieldData(Icons.face_outlined, 'Gender', user?.gender ?? '--'),
        if (role == 'BUYER' && user?.dob != null)
          _FieldData(Icons.calendar_today_outlined, 'Date of Birth', user?.dob ?? '--'),
      ],
    ));

    // 2. Role-specific Sections
    if (role == 'FPC') {
      sections.add(_ProfileSection(
        title: 'Business Details',
        icon: Icons.business_outlined,
        fields: [
          _FieldData(Icons.business_outlined, 'Company Name', user?.companyName ?? controller.companyName),
          _FieldData(Icons.assignment_outlined, 'Registration Number', user?.registrationNumber ?? '--'),
          _FieldData(Icons.receipt_long_outlined, 'GST Number', user?.gstNumber ?? '--'),
          _FieldData(Icons.badge_outlined, 'Contact Person', user?.contactPerson ?? '--'),
          _FieldData(Icons.phone_android_outlined, 'Contact Number', user?.contactNumber ?? '--'),
          _FieldData(Icons.map_outlined, 'Operating State', user?.operatingState ?? '--'),
          _FieldData(Icons.location_on_outlined, 'Office Address', user?.officeAddress ?? controller.address),
          _FieldData(Icons.info_outline, 'Approval Status', (user?.approvalStatus ?? 'pending').toUpperCase()),
        ],
      ));
    } else if (role == 'FARMER') {
      sections.add(_ProfileSection(
        title: 'Farming Details',
        icon: Icons.agriculture_outlined,
        fields: [
          _FieldData(Icons.work_outline, 'Experience Years', user?.experienceYears != null ? '${user?.experienceYears} Years' : '--'),
          _FieldData(Icons.category_outlined, 'Farm Type', user?.farmType ?? '--'),
          _FieldData(Icons.location_on_outlined, 'Address', user?.address ?? controller.address),
          _FieldData(Icons.card_membership_outlined, 'Aadhaar ID', user?.adharId ?? '--'),
        ],
      ));
    } else if (role == 'BUYER') {
      sections.add(_ProfileSection(
        title: 'KYC & Verification',
        icon: Icons.verified_user_outlined,
        fields: [
          _FieldData(Icons.work_outline, 'Occupation', user?.occupation ?? '--'),
          _FieldData(Icons.card_membership_outlined, 'Aadhaar Number', user?.aadhaarNumber ?? '--'),
          _FieldData(Icons.credit_card_outlined, 'PAN Number', user?.panNumber ?? '--'),
          _FieldData(Icons.verified_outlined, 'KYC Status', (user?.kycStatus ?? 'pending').toUpperCase()),
          _FieldData(Icons.check_circle_outlined, 'KYC Verified', user?.kycVerified == true ? 'YES' : 'NO'),
        ],
      ));
    } else if (role == 'ADMIN') {
      sections.add(_ProfileSection(
        title: 'Administrative Details',
        icon: Icons.admin_panel_settings_outlined,
        fields: [
          _FieldData(Icons.location_on_outlined, 'Address', controller.address),
          _FieldData(Icons.security_outlined, 'Role Access', 'Administrator'),
        ],
      ));
    }

    return Column(
      children: sections.map((section) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Icon(section.icon, color: accent, size: 20),
                    8.width,
                    Text(
                      section.title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: Colors.grey.withValues(alpha: 0.15),
              ),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: section.fields.length,
                separatorBuilder: (_, __) => Divider(
                  height: 1,
                  color: Colors.grey.withValues(alpha: 0.1),
                  indent: 60,
                ),
                itemBuilder: (context, i) =>
                    _InfoRow(field: section.fields[i], iconBg: iconBg, accent: accent),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.field,
    required this.iconBg,
    required this.accent,
  });

  final _FieldData field;
  final Color iconBg;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(field.icon, color: accent, size: 22),
          ),
          14.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  field.label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: AppColors.darkTextColor,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.4,
                  ),
                ),
                4.height,
                Text(
                  field.value.isEmpty ? '--' : field.value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    color: AppColors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldData {
  final IconData icon;
  final String label;
  final String value;
  _FieldData(this.icon, this.label, dynamic val)
      : value = (val == null || val.toString().trim() == 'null' || val.toString().trim().isEmpty)
            ? '--'
            : val.toString();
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
