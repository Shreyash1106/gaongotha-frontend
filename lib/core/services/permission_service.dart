import 'package:get_storage/get_storage.dart';
import '../../utils/misc/logger_service.dart';
import '../../utils/constants/local_storage_key_strings.dart';

class PermissionService {
  List<PermissionElement> _permissions = [];

  final _storage = GetStorage();

  Future<void> init() async {
    loadPermissions();
  }

  void setPermissions(List<PermissionElement> permissions) {
    LoggerService.log(
      'PermissionService: Setting ${permissions.length} permissions',
    );
    _permissions = permissions;
    _savePermissions();
  }

  void _savePermissions() {
    final List<Map<String, dynamic>> jsonList = _permissions
        .map((p) => p.toJson())
        .toList();
    _storage.write(LocalStorageKeyStrings.userPermissions, jsonList);
  }

  void loadPermissions() {
    final storedData = _storage.read(LocalStorageKeyStrings.userPermissions);
    if (storedData != null && storedData is List) {
      _permissions = storedData
          .map((e) => PermissionElement.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      LoggerService.log('PermissionService: No permissions found in storage');
    }
  }

  bool hasPermission(String code, {String action = 'read'}) {
    final bool isGuest = _storage.read(LocalStorageKeyStrings.userType) == 'guest';
    if (isGuest) {
      if (code.toLowerCase().trim() == 'p' && action.toLowerCase().trim() == 'read') {
        return true;
      }
      return false;
    }

    if (code.isEmpty) return false;

    final targetCode = code.toLowerCase().trim();
    final targetAction = action.toLowerCase().trim();

    final result = _permissions.any((p) {
      final permissionCode = p.permission?.code?.toLowerCase().trim();
      if (permissionCode != targetCode) return false;

      final hasAction =
          p.actions?.any((a) => a.toLowerCase().trim() == targetAction) ??
              false;
      return hasAction;
    });

    return result;
  }

  bool hasAnyPermission(List<String> codes, {String action = 'read'}) {
    if (codes.isEmpty) return false;
    return codes.any((code) => hasPermission(code, action: action));
  }

  bool hasAllPermissions(List<String> codes, {String action = 'read'}) {
    if (codes.isEmpty) return false;
    return codes.every((code) => hasPermission(code, action: action));
  }

  List<PermissionElement> getPermissions() {
    return List.unmodifiable(_permissions);
  }

  List<String> getPermissionCodes() {
    final List<String> codes = [];
    for (var p in _permissions) {
      final code = p.permission?.code;
      if (code != null) {
        codes.add(code);
      }
    }
    return codes;
  }

  List<String> getActionsForCode(String code) {
    final targetCode = code.toLowerCase().trim();
    for (var p in _permissions) {
      if (p.permission?.code?.toLowerCase().trim() == targetCode) {
        return p.actions ?? [];
      }
    }
    return [];
  }

  void clearPermissions() {
    _permissions = [];
    _storage.remove(LocalStorageKeyStrings.userPermissions);
  }

  bool hasPermissionsLoaded() {
    return _permissions.isNotEmpty;
  }

  int getPermissionCount() {
    return _permissions.length;
  }
}

class PermissionElement {
  final Permission? permission;
  final List<String>? actions;

  PermissionElement({this.permission, this.actions});

  factory PermissionElement.fromJson(Map<String, dynamic> json) {
    return PermissionElement(
      permission: json['permission'] != null
          ? Permission.fromJson(json['permission'] as Map<String, dynamic>)
          : null,
      actions: json['actions'] != null
          ? List<String>.from(json['actions'] as List)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (permission != null) 'permission': permission!.toJson(),
      if (actions != null) 'actions': actions,
    };
  }
}

class Permission {
  final String? code;

  Permission({this.code});

  factory Permission.fromJson(Map<String, dynamic> json) {
    return Permission(
      code: json['code'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
    };
  }
}
