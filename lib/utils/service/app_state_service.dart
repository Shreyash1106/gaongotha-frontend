import 'package:mw_clothing_app/features/profile/controller/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/permission_service.dart';
import '../constants/local_storage_key_strings.dart';
import '../dependency_locator.dart';
import '../navigation/app_routes.dart';
import '../misc/logger_service.dart';

class AppStateService extends GetxController {
  bool isLoggedIn = false;
  String? userId;
  String? programId;
  String? tenantId;
  String? clientId;

  @override
  void onInit() {
    fetchFromLocalStorage();
    _loadAppVersionAndInitialize();
    super.onInit();
  }

  Future<void> _loadAppVersionAndInitialize() async {
    final String storedClientId = GetStorage().read(LocalStorageKeyStrings.signUpClientId) ?? "38ba8938-a9fc-4659-a606-d3c5a069ea86";
    await initializeAppData(storedClientId);
  }

  fetchFromLocalStorage() {
    isLoggedIn = GetStorage().read(LocalStorageKeyStrings.isLogin) ?? false;
    userId = GetStorage().read(LocalStorageKeyStrings.loggedInUserId);
    programId = GetStorage().read(LocalStorageKeyStrings.programId);
    tenantId = GetStorage().read(LocalStorageKeyStrings.tenantId);
    clientId = GetStorage().read(LocalStorageKeyStrings.clientId);
    _loadLocale();
    getIt<PermissionService>().loadPermissions();
    update();
  }

  Future<void> clearLogin() async {
    isLoggedIn = false;
    userId = null;
    programId = null;
    getIt<PermissionService>().clearPermissions();
    await GetStorage().erase();
    LocalStorageKeyStrings.appNavKey.currentContext?.go(AppRoutes.root);
    update();
  }

  static AppStateService to() {
    if (!Get.isRegistered<AppStateService>()) {
      Get.put(AppStateService());
    }
    return Get.find<AppStateService>();
  }

  /// Get the current program ID
  String getProgramId() {
    return programId ?? '';
  }

  /// Get the current user ID
  String getUserId() {
    return userId ?? '';
  }

  /// Get the current tenant ID
  String getTenantId() {
    return tenantId ?? '';
  }

  // Locale Management
  Locale? _locale;
  Locale? get locale => _locale;

  void changeLocale(String languageCode) {
    final newLocale = Locale(languageCode);
    _locale = newLocale;
    Get.updateLocale(newLocale);
    GetStorage().write(LocalStorageKeyStrings.locale, languageCode);
    update();
  }
/// update time call only this 
/// AppStateService.to().changeLocale('es');

  Future<void> _loadLocale() async {
    final savedLocale = GetStorage().read(LocalStorageKeyStrings.locale);
    if (savedLocale != null) {
      _locale = Locale(savedLocale);
      Get.updateLocale(_locale!);
    } else {
      _locale = const Locale('en'); 
    }
  }

  Future<void> initializeAppData(String hardcodedClientId) async {
    final storage = GetStorage();
    storage.write(LocalStorageKeyStrings.clientId, hardcodedClientId);
    clientId = hardcodedClientId;
    update();

    final userId = storage.read(LocalStorageKeyStrings.loggedInUserId);

    if (userId != null) {
      // Load User Profile and get Role ID
      try {
        final profileController = Get.isRegistered<ProfileController>()
            ? Get.find<ProfileController>()
            : Get.put(ProfileController());
        
        final roleId = await profileController.loadUserData(clientId: hardcodedClientId);
        storage.write(LocalStorageKeyStrings.roleId, roleId);
      } catch (e, stackTrace) {
        LoggerService.error("Error fetching profile details: $e", e, stackTrace);
      }
    }
  }
}
