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

class ProfileController extends GetxController {
  static const String profileHeaderId = 'profile_header';
  static const String profileDataId = 'profile_data';
  static const String loadingId = 'loading';
  static const String editModeId = 'edit_mode';

  final ProfileRepository _profileRepository = ProfileRepositoryImpl();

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
    super.onClose();
  }

  Future<String> loadUserData({String? clientId}) async {
    try {
      isLoading = true;
      update([loadingId]);

      final storage = GetStorage();
      final effectiveClientId =
          clientId ?? storage.read(LocalStorageKeyStrings.clientId);
      final userId = storage.read(LocalStorageKeyStrings.loggedInUserId);

      if (userId == null) {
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

      if (mapping?.client?.orgnDetails?.isNotEmpty ?? false) {
        companyName = mapping?.client?.orgnDetails?.first.orgnName ?? '--';
      } else if (mapping?.department?.name != null && mapping!.department!.name!.isNotEmpty) {
        companyName = mapping.department!.name!;
      } else {
        companyName = storage.read('company_name') ?? 'Gaon Gotha Member';
      }

      String? orgAddress;
      email = userProfile.email ?? storage.read('user_email') ?? storage.read(LocalStorageKeyStrings.savedEmail) ?? '--';
      
      final phoneVal = userProfile.phone ?? storage.read(LocalStorageKeyStrings.phoneNo) ?? storage.read('user_phone') ?? storage.read('phone') ?? storage.read('mobile');
      contact = (phoneVal != null && phoneVal.toString().trim().isNotEmpty && phoneVal.toString() != 'null')
          ? phoneVal.toString().trim()
          : '--';
      
      profileImage = userProfile.profileImage ?? '';
      LoggerService.log('Extracted profile_image from API: $profileImage');

      final pd = userProfile.personalDetails;
      String? computedAddress;
      if (pd != null) {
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
        if (orgAddress != null && orgAddress.isNotEmpty) {
          computedAddress = orgAddress;
        } else if (mapping?.client?.orgnDetails?.isNotEmpty ?? false) {
          computedAddress = mapping?.client?.orgnDetails?.first.address;
        }
      }
      if (computedAddress == null || computedAddress.isEmpty) {
        if (mapping?.location != null) {
          computedAddress = mapping!.location!.address ?? mapping!.location!.name;
        }
      }
      if (computedAddress == null || computedAddress.isEmpty) {
        computedAddress = storage.read('user_address') ?? storage.read('address');
      }

      address = (computedAddress != null && computedAddress.trim().isNotEmpty && computedAddress != 'null')
          ? computedAddress.trim()
          : '--';

      isLoading = false;
      update([profileHeaderId, profileDataId, loadingId]);
      return roleId;
    } catch (e) {
      isLoading = false;
      update([loadingId]);
      if (e is DioException) {
        DioExceptionHandler.instance.handle(e);
      }
      return roleId;
    }
  }

  void enterEditMode() {
    editNameController.text = userName.trim();
    editUsernameController.text = userName.trim();
    editCompanyController.text = (companyName == '--' || companyName.isEmpty)
        ? ''
        : companyName;
    editEmailController.text = (email == '--' || email.isEmpty) ? '' : email;
    editAddressController.text = (address == '--' || address.isEmpty)
        ? ''
        : address;
     isEditing = true;
    update([editModeId, profileHeaderId, profileDataId]);
  }

  void cancelEditMode() {
    isEditing = false;
    localImageFile = null;
    loadUserData();
    update([editModeId, profileHeaderId, profileDataId]);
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

      final fullName = editUsernameController.text.trim();
      final nameParts = fullName.split(' ');
      final firstName = nameParts.first;
      final lastName = nameParts.length > 1
          ? nameParts.sublist(1).join(' ')
          : '';

      final Map<String, dynamic> data = {
        "first_name": firstName,
        "last_name": lastName,
      };

      if (editAddressController.text.trim().isNotEmpty) {
        data["personal_details"] = {
          "house_no": editAddressController.text.trim(),
        };
      }

      if (currentUser?.middleName != null) {
        data["middle_name"] = currentUser!.middleName;
      }
      if (currentUser?.dateOfBirth != null) {
        data["date_of_birth"] =
            "${currentUser!.dateOfBirth!.year.toString().padLeft(4, '0')}-${currentUser!.dateOfBirth!.month.toString().padLeft(2, '0')}-${currentUser!.dateOfBirth!.day.toString().padLeft(2, '0')}";
      }
      if (currentUser?.gender != null) {
        data["gender"] = currentUser!.gender;
      }

      final success = await _profileRepository.updateProfileInfo(
        clientId,
        userId,
        data,
      );

      if (success) {
        userName = fullName;
        companyName = editCompanyController.text.trim().isEmpty
            ? '--'
            : editCompanyController.text.trim();
        email = editEmailController.text.trim().isEmpty
            ? '--'
            : editEmailController.text.trim();
        address = editAddressController.text.trim().isEmpty
            ? '--'
            : editAddressController.text.trim();
        storage.write('user_address', address);

        isEditing = false;
        ToastServices.success(
          'Profile Updated',
          'Your profile has been updated successfully.',
          duration: const Duration(seconds: 2),
        );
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

  final ImagePicker _imagePicker = ImagePicker();

  Future<void> pickImageFromGallery() async {
    final XFile? picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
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
      imageQuality: 80,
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
    await _updateImageApi(imagePath: "");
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
      LoggerService.log('Failed to update profile image via API: $e');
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
                  'Confirm Logout',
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
                          'Logout',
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
}
