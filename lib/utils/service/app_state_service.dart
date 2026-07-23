import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/permission_service.dart';
import '../../core/localization/language_manager.dart';
import '../constants/local_storage_key_strings.dart';
import '../dependency_locator.dart';
import '../navigation/app_routes.dart';
import '../networks/network_service.dart';

class AppStateService extends GetxController {
  bool isLoggedIn = false;
  String? userId;
  String? programId;
  String? tenantId;
  String? clientId;
  String? roleName;

  final LanguageManager languageManager = LanguageManager();

  @override
  void onInit() {
    fetchFromLocalStorage();
    _loadAppVersionAndInitialize();
    languageManager.addListener(() {
      update();
    });
    super.onInit();
  }

  Future<void> _loadAppVersionAndInitialize() async {
    final String storedClientId = GetStorage().read(LocalStorageKeyStrings.signUpClientId) ?? "38ba8938-a9fc-4659-a606-d3c5a069ea86";
    await initializeAppData(storedClientId);
  }

  fetchFromLocalStorage() {
    final storage = GetStorage();
    final isLoginFlag = storage.read(LocalStorageKeyStrings.isLogin) ?? false;
    final token = storage.read(LocalStorageKeyStrings.accessToken)?.toString() ?? storage.read('access_token')?.toString() ?? '';
    final refreshToken = storage.read(LocalStorageKeyStrings.refreshToken)?.toString() ?? storage.read('refresh_token')?.toString() ?? '';

    isLoggedIn = isLoginFlag || token.isNotEmpty || refreshToken.isNotEmpty;
    if (isLoggedIn && !isLoginFlag) {
      storage.write(LocalStorageKeyStrings.isLogin, true);
    }
    if (token.isNotEmpty && getIt.isRegistered<NetworkService>()) {
      getIt<NetworkService>().updateAuthToken(token);
    }

    userId = storage.read(LocalStorageKeyStrings.loggedInUserId)?.toString() ?? storage.read('user_id')?.toString() ?? storage.read('id')?.toString();
    programId = storage.read(LocalStorageKeyStrings.programId);
    tenantId = storage.read(LocalStorageKeyStrings.tenantId);
    clientId = storage.read(LocalStorageKeyStrings.clientId);
    roleName = storage.read('roleName') ?? storage.read('role_name');
    _loadLocale();
    if (getIt.isRegistered<PermissionService>()) {
      getIt<PermissionService>().loadPermissions();
    }
    update();
  }

  Future<void> clearLogin() async {
    isLoggedIn = false;
    userId = null;
    programId = null;
    roleName = null;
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
  Locale? get locale => languageManager.locale;

  void changeLocale(String languageCode) {
    languageManager.changeLanguage(languageCode);
  }

  Future<void> _loadLocale() async {
    // Managed internally by LanguageManager constructor
  }

  Future<void> initializeAppData(String hardcodedClientId) async {
    final storage = GetStorage();
    storage.write(LocalStorageKeyStrings.clientId, hardcodedClientId);
    clientId = hardcodedClientId;
    update();
  }
}
