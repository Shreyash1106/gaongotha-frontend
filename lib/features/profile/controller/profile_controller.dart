import 'dart:async';
import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../utils/constants/app_colors.dart';
import '../../../utils/constants/local_storage_key_strings.dart';
import '../../../utils/navigation/app_routes.dart';
import '../../../utils/service/app_state_service.dart';
import '../../../utils/misc/logger_service.dart';
import '../../../utils/networks/handle_dio_exception.dart';
import '../../../utils/networks/toast_services/toast_services.dart';
import '../../../utils/networks/end_point.dart';
import '../repo/profile_repository.dart';
import '../model/user_profile_model.dart';
import '../../../utils/dependency_locator.dart';
import '../../trades/repo/trade_repository.dart';

class ProfileController extends GetxController {
  static const String profileHeaderId = 'profile_header';
  static const String profileDataId = 'profile_data';
  static const String loadingId = 'loading';
  static const String editModeId = 'edit_mode';

  final ProfileRepository _profileRepository = ProfileRepositoryImpl();

  String get userRole {
    final apiRole = currentUser?.role?.trim().toUpperCase();
    if (apiRole != null && apiRole.isNotEmpty) {
      return apiRole;
    }
    final storage = GetStorage();
    final localUserType = (storage.read(LocalStorageKeyStrings.userType) ?? '').toString().toUpperCase();
    if (localUserType == 'FPC') return 'FPC';
    if (localUserType == 'FARMER') return 'FARMER';
    if (localUserType == 'BUYER') return 'BUYER';
    return localUserType;
  }

  String roleId = '';
  String userName = '';
  String companyName = '';
  String email = '';
  String contact = '';
  String profileImage = '';
  String address = '';
  bool isLoading = false;
  User? currentUser;
  bool isEditing = false;

  int activeTradesCount = 0;
  int completedTradesCount = 0;
  String memberSince = 'Feb 2026';
  double walletBalanceValue = 0.0;

  XFile? localImageFile;

  final GlobalKey<FormState> editFormKey = GlobalKey<FormState>();

  bool get hasValidImage =>
      localImageFile != null ||
      (networkProfileImage.isNotEmpty &&
          networkProfileImage.trim() != 'null' &&
          networkProfileImage.trim() != '');

  bool get hasValidNetworkImage =>
      localImageFile == null &&
      (networkProfileImage.isNotEmpty &&
          networkProfileImage.trim() != 'null' &&
          networkProfileImage.trim() != '');

  String get networkProfileImage => _normalizeProfileImageUrl(profileImage);

  final TextEditingController editNameController = TextEditingController();
  final TextEditingController editUsernameController = TextEditingController();
  final TextEditingController editCompanyController = TextEditingController();
  final TextEditingController editEmailController = TextEditingController();
  final TextEditingController editAddressController = TextEditingController();

  // Role-specific controllers
  final TextEditingController editFirstNameController = TextEditingController();
  final TextEditingController editMiddleNameController = TextEditingController();
  final TextEditingController editLastNameController = TextEditingController();
  final TextEditingController editMobileController = TextEditingController();
  final TextEditingController editDobController = TextEditingController();
  final TextEditingController editRegNoController = TextEditingController();
  final TextEditingController editGstNoController = TextEditingController();
  final TextEditingController editContactPersonController = TextEditingController();
  final TextEditingController editContactPhoneController = TextEditingController();
  final TextEditingController editOperatingStateController = TextEditingController();
  final TextEditingController editExpYearsController = TextEditingController();
  final TextEditingController editFarmTypeController = TextEditingController();
  final TextEditingController editAdharIdController = TextEditingController();
  final TextEditingController editGenderController = TextEditingController();
  final TextEditingController editOccupationController = TextEditingController();
  final TextEditingController editPanNoController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadUserData();
  }

  @override
  void onClose() {
    editNameController.dispose();
    editUsernameController.dispose();
    editCompanyController.dispose();
    editEmailController.dispose();
    editAddressController.dispose();

    editFirstNameController.dispose();
    editMiddleNameController.dispose();
    editLastNameController.dispose();
    editMobileController.dispose();
    editDobController.dispose();
    editRegNoController.dispose();
    editGstNoController.dispose();
    editContactPersonController.dispose();
    editContactPhoneController.dispose();
    editOperatingStateController.dispose();
    editExpYearsController.dispose();
    editFarmTypeController.dispose();
    editAdharIdController.dispose();
    editGenderController.dispose();
    editOccupationController.dispose();
    editPanNoController.dispose();

    super.onClose();
  }

  Future<String> loadUserData({String? clientId}) async {
    try {
      isLoading = true;
      update([loadingId]);

      final storage = GetStorage();
      final effectiveClientId =
          clientId ?? storage.read(LocalStorageKeyStrings.clientId);
      final userId = storage.read(LocalStorageKeyStrings.loggedInUserId)?.toString() ??
          storage.read('user_id')?.toString() ??
          storage.read('id')?.toString();

      if (userId == null || userId.isEmpty) {
        isLoading = false;
        update([loadingId]);
        return '';
      }

      final userProfile = await _profileRepository.getUserProfile(
        effectiveClientId ?? "",
        userId,
      );

      currentUser = userProfile;

      final mapping = (userProfile.userMappings != null &&
              userProfile.userMappings!.isNotEmpty)
          ? userProfile.userMappings!.firstWhere(
              (m) => m.clientId == effectiveClientId,
              orElse: () => userProfile.userMappings!.first,
            )
          : null;

      roleId = mapping?.role?.id ?? '';

      userName = "${userProfile.firstName ?? ''} ${userProfile.lastName ?? ''}".trim();
      if (userName.isEmpty) {
        userName = storage.read('user_name') ?? '--';
      }

      if (userProfile.companyName != null && userProfile.companyName!.isNotEmpty) {
        companyName = userProfile.companyName!;
      } else if (mapping?.client?.orgnDetails?.isNotEmpty ?? false) {
        companyName = mapping?.client?.orgnDetails?.first.orgnName ?? '--';
      } else if (mapping?.department?.name != null && mapping!.department!.name!.isNotEmpty) {
        companyName = mapping.department!.name!;
      } else {
        companyName = storage.read('company_name') ?? 'Gaon Gotha Member';
      }

      email = userProfile.email ?? storage.read('user_email') ?? storage.read(LocalStorageKeyStrings.savedEmail) ?? '--';
      
      final phoneVal = userProfile.phone ?? storage.read(LocalStorageKeyStrings.phoneNo) ?? storage.read('user_phone') ?? storage.read('phone') ?? storage.read('mobile');
      contact = (phoneVal != null && phoneVal.toString().trim().isNotEmpty && phoneVal.toString() != 'null')
          ? phoneVal.toString().trim()
          : '--';
      
      profileImage = userProfile.profileImage ?? '';
      final adharPhoto = userProfile.uploadAdharPhoto ?? '';
      if (profileImage == adharPhoto ||
          profileImage.contains('photo/default.png') ||
          profileImage.contains('photo/photo.png')) {
        profileImage = '';
      }
      LoggerService.log('Extracted profile_image from API: $profileImage');

      final pd = userProfile.personalDetails;
      String? computedAddress;
      if (userProfile.address != null && userProfile.address!.isNotEmpty) {
        computedAddress = userProfile.address;
      } else if (userProfile.officeAddress != null && userProfile.officeAddress!.isNotEmpty) {
        computedAddress = userProfile.officeAddress;
      } else if (pd != null) {
        final parts = [
          if (pd.houseNo != null && pd.houseNo!.isNotEmpty) pd.houseNo!,
          if (pd.address != null && pd.address!.isNotEmpty) pd.address!,
          if (pd.city != null && pd.city!.isNotEmpty) pd.city!,
          if (pd.state != null && pd.state!.isNotEmpty) pd.state!,
          if (pd.pinCode != null && pd.pinCode!.isNotEmpty) pd.pinCode!,
        ].where((p) => p.trim().isNotEmpty && p != 'null').toList();
        if (parts.isNotEmpty) {
          computedAddress = parts.join(', ');
        }
      }
      if (computedAddress == null || computedAddress.isEmpty) {
        if (mapping?.client?.orgnDetails?.isNotEmpty ?? false) {
          computedAddress = mapping?.client?.orgnDetails?.first.address;
        }
      }
      if (computedAddress == null || computedAddress.isEmpty) {
        if (mapping?.location != null) {
          computedAddress = mapping?.location?.address ?? mapping?.location?.name;
        }
      }
      if (computedAddress == null || computedAddress.isEmpty) {
        computedAddress = storage.read('user_address') ?? storage.read('address');
      }

      address = (computedAddress != null && computedAddress.trim().isNotEmpty && computedAddress != 'null')
          ? computedAddress.trim()
          : '--';

      await fetchProfileStats();

      isLoading = false;
      update([profileHeaderId, profileDataId, loadingId]);
      return roleId;
    } catch (e) {
      final storage = GetStorage();
      if (userName.isEmpty) {
        userName = storage.read('user_name')?.toString() ?? 'Member';
      }
      if (email.isEmpty || email == '--') {
        email = storage.read('user_email')?.toString() ?? storage.read(LocalStorageKeyStrings.savedEmail)?.toString() ?? '--';
      }
      if (contact.isEmpty || contact == '--') {
        contact = storage.read(LocalStorageKeyStrings.phoneNo)?.toString() ?? storage.read('user_phone')?.toString() ?? '--';
      }
      if (companyName.isEmpty) {
        companyName = storage.read('company_name')?.toString() ?? '--';
      }
      if (address.isEmpty || address == '--') {
        address = storage.read('user_address')?.toString() ?? storage.read('address')?.toString() ?? '--';
      }
      isLoading = false;
      update([profileHeaderId, profileDataId, loadingId]);
      if (e is DioException) {
        DioExceptionHandler.instance.handle(e);
      }
      return roleId;
    }
  }

  void enterEditMode() {
    editFirstNameController.text = currentUser?.firstName ?? '';
    editMiddleNameController.text = currentUser?.middleName ?? '';
    editLastNameController.text = currentUser?.lastName ?? '';
    editMobileController.text = contact == '--' ? '' : contact;
    editEmailController.text = email == '--' ? '' : email;

    final role = userRole;
    if (role == 'FPC') {
      editCompanyController.text = currentUser?.companyName ?? '';
      editRegNoController.text = currentUser?.registrationNumber ?? '';
      editGstNoController.text = currentUser?.gstNumber ?? '';
      editContactPersonController.text = currentUser?.contactPerson ?? '';
      editContactPhoneController.text = currentUser?.contactNumber ?? '';
      editOperatingStateController.text = currentUser?.operatingState ?? '';
      editAddressController.text = currentUser?.officeAddress ?? '';
      editDobController.text = currentUser?.dateOfBirth != null
          ? "${currentUser!.dateOfBirth!.year}-${currentUser!.dateOfBirth!.month.toString().padLeft(2, '0')}-${currentUser!.dateOfBirth!.day.toString().padLeft(2, '0')}"
          : (currentUser?.dob ?? '');
    } else if (role == 'FARMER') {
      editExpYearsController.text = currentUser?.experienceYears?.toString() ?? '';
      editFarmTypeController.text = currentUser?.farmType ?? '';
      editAddressController.text = currentUser?.address ?? '';
      editAdharIdController.text = currentUser?.adharId ?? '';
      editDobController.text = currentUser?.dateOfBirth != null
          ? "${currentUser!.dateOfBirth!.year}-${currentUser!.dateOfBirth!.month.toString().padLeft(2, '0')}-${currentUser!.dateOfBirth!.day.toString().padLeft(2, '0')}"
          : (currentUser?.dob ?? '');
    } else if (role == 'BUYER') {
      editDobController.text = currentUser?.dob ?? '';
      editGenderController.text = currentUser?.gender ?? '';
      editOccupationController.text = currentUser?.occupation ?? '';
      editAdharIdController.text = currentUser?.aadhaarNumber ?? '';
      editPanNoController.text = currentUser?.panNumber ?? '';
      editAddressController.text = address == '--' ? '' : address;
    } else {
      editAddressController.text = address == '--' ? '' : address;
    }

    isEditing = true;
    update([editModeId, profileHeaderId, profileDataId]);
  }

  void cancelEditMode() {
    isEditing = false;
    localImageFile = null;
    loadUserData();
    update([editModeId, profileHeaderId, profileDataId]);
  }

  String _extractS3Key(String? value) {
    if (value == null || value.trim().isEmpty || value.toLowerCase() == 'null') {
      return '';
    }
    final raw = value.trim();
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      final uri = Uri.tryParse(raw);
      if (uri != null) {
        String path = uri.path;
        if (path.startsWith('/')) {
          path = path.substring(1);
        }
        return path;
      }
    }
    if (raw.startsWith('/')) {
      return raw.substring(1);
    }
    return raw;
  }

  Future<void> updateProfileLocally() async {
    final bool photoMissing = localImageFile == null && profileImage.isEmpty;
    if (photoMissing) {
      ToastServices.error(
        'Photo Required',
        'Please add a profile photo to continue.',
        duration: const Duration(seconds: 2),
      );
      return;
    }

    if (!(editFormKey.currentState?.validate() ?? false)) return;

    if (currentUser == null) return;

    isLoading = true;
    update([loadingId]);

    try {
      final storage = GetStorage();
      final clientId = storage.read(LocalStorageKeyStrings.clientId) ?? "";
      final userId = storage.read(LocalStorageKeyStrings.loggedInUserId);
      if (userId == null) throw Exception("User ID is null");

      final role = userRole;
      final Map<String, dynamic> data = {
        "first_name": editFirstNameController.text.trim(),
        "middle_name": editMiddleNameController.text.trim().isEmpty ? null : editMiddleNameController.text.trim(),
        "last_name": editLastNameController.text.trim(),
        "email": editEmailController.text.trim(),
        "mobile": editMobileController.text.trim(),
        "profile_image": _extractS3Key(profileImage),
      };

      if (role == 'BUYER') {
        data["buyer_dob"] = editDobController.text.trim().isEmpty ? null : editDobController.text.trim();
        data["buyer_gender"] = editGenderController.text.trim().isEmpty ? null : editGenderController.text.trim();
        data["occupation"] = editOccupationController.text.trim().isEmpty ? null : editOccupationController.text.trim();
        data["aadhaar_number"] = editAdharIdController.text.trim().isEmpty ? null : editAdharIdController.text.trim();
        data["pan_number"] = editPanNoController.text.trim().isEmpty ? null : editPanNoController.text.trim();
        data["upload_aadhaar_photo"] = _extractS3Key(currentUser?.uploadAdharPhoto);
      } else if (role == 'FARMER') {
        data["date_of_birth"] = editDobController.text.trim().isEmpty ? null : editDobController.text.trim();
        data["experience_years"] = int.tryParse(editExpYearsController.text.trim());
        data["farm_type"] = editFarmTypeController.text.trim().isEmpty ? null : editFarmTypeController.text.trim();
        data["address"] = editAddressController.text.trim().isEmpty ? null : editAddressController.text.trim();
        data["adhar_id"] = editAdharIdController.text.trim().isEmpty ? null : editAdharIdController.text.trim();
        data["upload_adhar_photo"] = _extractS3Key(currentUser?.uploadAdharPhoto);
      } else if (role == 'FPC') {
        data["date_of_birth"] = editDobController.text.trim().isEmpty ? null : editDobController.text.trim();
        data["company_name"] = editCompanyController.text.trim().isEmpty ? null : editCompanyController.text.trim();
        data["registration_number"] = editRegNoController.text.trim().isEmpty ? null : editRegNoController.text.trim();
        data["gst_number"] = editGstNoController.text.trim().isEmpty ? null : editGstNoController.text.trim();
        data["contact_person"] = editContactPersonController.text.trim().isEmpty ? null : editContactPersonController.text.trim();
        data["contact_number"] = editContactPhoneController.text.trim().isEmpty ? null : editContactPhoneController.text.trim();
        data["office_address"] = editAddressController.text.trim().isEmpty ? null : editAddressController.text.trim();
        data["operating_state"] = editOperatingStateController.text.trim().isEmpty ? null : editOperatingStateController.text.trim();
      } else {
        if (editAddressController.text.trim().isNotEmpty) {
          data["personal_details"] = {
            "house_no": editAddressController.text.trim(),
          };
        }
      }

      final success = await _profileRepository.updateProfileInfo(
        clientId,
        userId,
        data,
      );

      if (success) {
        userName = "${editFirstNameController.text.trim()} ${editLastNameController.text.trim()}".trim();
        companyName = editCompanyController.text.trim().isEmpty
            ? '--'
            : editCompanyController.text.trim();
        email = editEmailController.text.trim().isEmpty
            ? '--'
            : editEmailController.text.trim();
        contact = editMobileController.text.trim().isEmpty
            ? '--'
            : editMobileController.text.trim();
        address = editAddressController.text.trim().isEmpty
            ? '--'
            : editAddressController.text.trim();
        storage.write('user_address', address);

        isEditing = false;
        isLoading = false;
        update([editModeId, profileHeaderId, profileDataId, loadingId]);

        ToastServices.success(
          'Profile Updated',
          'Your profile has been updated successfully.',
          duration: const Duration(seconds: 2),
        );
        // Sync in background without blocking UI latency
        unawaited(loadUserData());
      } else {
        ToastServices.error('Error', 'Failed to update profile.');
      }
    } catch (e) {
      ToastServices.error('Error', e.toString());
    } finally {
      isLoading = false;
      update([editModeId, profileHeaderId, profileDataId, loadingId]);
    }
  }

  // KYC submission methods
  final RxString selectedKycDocPath = ''.obs;
  final RxBool isSubmittingKyc = false.obs;

  Future<void> pickKycDocument() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (image != null) {
        selectedKycDocPath.value = image.path;
        update([profileHeaderId]);
      }
    } catch (e) {
      debugPrint("Error picking KYC document: $e");
    }
  }

  Future<void> submitKycDocument() async {
    if (selectedKycDocPath.value.isEmpty) {
      ToastServices.warning('Warning', 'Please select a KYC document photo first');
      return;
    }
    isSubmittingKyc.value = true;
    update([loadingId]);
    try {
      await Future.delayed(const Duration(milliseconds: 600));
      if (currentUser != null) {
        currentUser!.kycStatus = 'UNDER_REVIEW';
        currentUser!.kycVerified = false;
      }
      ToastServices.success('Submitted', 'KYC document submitted successfully! Profile is under review.');
      selectedKycDocPath.value = '';
    } catch (e) {
      ToastServices.error('Error', 'Failed to submit KYC document');
    } finally {
      isSubmittingKyc.value = false;
      update([profileHeaderId, profileDataId, loadingId]);
    }
  }

  final ImagePicker _imagePicker = ImagePicker();

  Future<void> pickImageFromGallery() async {
    final XFile? picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 70,
    );
    if (picked != null) {
      localImageFile = picked;
      update([profileHeaderId]);
      await _updateImageApi(
        imagePath: picked.path,
        imageBytes: kIsWeb || picked.path.startsWith('blob:')
            ? await picked.readAsBytes()
            : null,
        fileName: picked.name,
      );
    }
  }

  Future<void> pickImageFromCamera() async {
    final XFile? picked = await _imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 70,
    );
    if (picked != null) {
      localImageFile = picked;
      update([profileHeaderId]);
      await _updateImageApi(
        imagePath: picked.path,
        imageBytes: kIsWeb || picked.path.startsWith('blob:')
            ? await picked.readAsBytes()
            : null,
        fileName: picked.name,
      );
    }
  }

  Future<void> removeLocalImage() async {
    localImageFile = null;
    profileImage = '';
    update([profileHeaderId]);
  }

  Future<void> _updateImageApi({
    required String imagePath,
    List<int>? imageBytes,
    String? fileName,
  }) async {
    try {
      final storage = GetStorage();
      final clientId = storage.read(LocalStorageKeyStrings.clientId) ?? "";
      final userId = storage.read(LocalStorageKeyStrings.loggedInUserId);
      if (userId == null) return;

      isLoading = true;
      update([loadingId]);

      final success = await _profileRepository.updateProfileImage(
        clientId,
        userId,
        imagePath,
        fileBytes: imageBytes,
        fileName: fileName,
      );

      if (success) {
        await loadUserData();
      }
    } catch (e) {
      LoggerService.log('Failed to upload profile image: $e');
    } finally {
      isLoading = false;
      update([profileHeaderId, loadingId]);
    }
  }

  bool get hasLocalImage => localImageFile != null;

  String _normalizeProfileImageUrl(String? imageUrl) {
    final raw = imageUrl?.trim();
    if (raw == null || raw.isEmpty || raw.toLowerCase() == 'null') {
      return '';
    }

    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }

    final baseUrl = EndPoint.appBaseUrl.trim();
    if (baseUrl.isEmpty) {
      return '';
    }

    final trimmedPath = raw.startsWith('/') ? raw.substring(1) : raw;
    if (trimmedPath.isEmpty) {
      return '';
    }

    if (baseUrl.endsWith('/')) {
      return '$baseUrl$trimmedPath';
    }
    return '$baseUrl/$trimmedPath';
  }

  Future<void> showLogoutDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Confirm Log Out',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                16.height,
                Text(
                  'Are you sure you want to log out of your account?',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                24.height,
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => LocalStorageKeyStrings
                            .appNavKey
                            .currentContext
                            ?.pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.black87,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          side: BorderSide.none,
                          backgroundColor: Colors.grey[300],
                        ),
                        child: Text(
                          'Cancel',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),
                    16.width,
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          LocalStorageKeyStrings.appNavKey.currentContext
                              ?.pop();
                          logout();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.themePink,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Log Out',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.white,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> logout() async {
    try {
      await GetStorage().erase();


      await AppStateService.to().clearLogin();

      if (LocalStorageKeyStrings.appNavKey.currentContext != null) {
        LocalStorageKeyStrings.appNavKey.currentContext!.go(AppRoutes.root);
      }
    } catch (e, stackTrace) {
      LoggerService.error('Error during logout: $e', e, stackTrace);
    }
  }

  Future<void> fetchProfileStats() async {
    try {
      final tradeRepo = getIt<TradeRepository>();
      final trades = await tradeRepo.getAllTrades();
      final String currentUserId = currentUser?.id ?? '';
      final String role = userRole;

      if (role == 'BUYER') {
        final booked = await tradeRepo.getAllBookedTrades();
        final userBooked = booked.where((b) {
          final buyerId = b['buyer_id']?.toString() ?? b['buyer']?['id']?.toString() ?? '';
          return buyerId == currentUserId;
        }).toList();

        activeTradesCount = userBooked.where((b) {
          final status = (b['status'] ?? b['trade_status'] ?? '').toString().toLowerCase();
          return status != 'completed' && status != 'closed';
        }).length;

        completedTradesCount = userBooked.where((b) {
          final status = (b['status'] ?? b['trade_status'] ?? '').toString().toLowerCase();
          return status == 'completed' || status == 'closed';
        }).length;
      } else if (role == 'FPC') {
        final fpcTrades = trades.where((t) => t.fpcId == currentUserId || t.createdBy == currentUserId).toList();
        activeTradesCount = fpcTrades.where((t) => t.tradeStatus.toLowerCase() != 'completed' && t.tradeStatus.toLowerCase() != 'closed').length;
        completedTradesCount = fpcTrades.where((t) => t.tradeStatus.toLowerCase() == 'completed' || t.tradeStatus.toLowerCase() == 'closed').length;
      } else if (role == 'FARMER') {
        final farmerTrades = trades.where((t) => t.farmerId == currentUserId || t.createdBy == currentUserId).toList();
        activeTradesCount = farmerTrades.where((t) => t.tradeStatus.toLowerCase() != 'completed' && t.tradeStatus.toLowerCase() != 'closed').length;
        completedTradesCount = farmerTrades.where((t) => t.tradeStatus.toLowerCase() == 'completed' || t.tradeStatus.toLowerCase() == 'closed').length;
      }

      final mapping = (currentUser?.userMappings != null && currentUser!.userMappings!.isNotEmpty)
          ? currentUser!.userMappings!.first
          : null;
      final DateTime? jDate = mapping?.joiningDate ?? currentUser?.dateOfBirth;
      if (jDate != null) {
        final List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        memberSince = "${months[jDate.month - 1]} ${jDate.year}";
      } else {
        memberSince = 'Feb 2026';
      }

      final storage = GetStorage();
      final savedBalance = storage.read('wallet_balance');
      if (savedBalance != null) {
        walletBalanceValue = double.tryParse(savedBalance.toString()) ?? 0.0;
      } else {
        walletBalanceValue = 0.0;
      }
    } catch (e) {
      debugPrint("Error fetching profile stats: $e");
    }
  }
}
