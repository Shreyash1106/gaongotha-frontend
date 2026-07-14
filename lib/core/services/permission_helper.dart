import '../../utils/dependency_locator.dart';
import 'permission_service.dart';

class PermissionHelper {
  PermissionHelper._();

  static PermissionService get _service => getIt<PermissionService>();

  static bool hasPermission(String code, {String action = 'read'}) {
    return _service.hasPermission(code, action: action);
  }

  static bool hasAnyPermission(List<String> codes, {String action = 'read'}) {
    return _service.hasAnyPermission(codes, action: action);
  }

  static bool hasAllPermissions(List<String> codes, {String action = 'read'}) {
    return _service.hasAllPermissions(codes, action: action);
  }


  static List<String> getPermissionCodes() {
    return _service.getPermissionCodes();
  }

  static List<String> getActionsForCode(String code) {
    return _service.getActionsForCode(code);
  }

  static bool hasPermissionsLoaded() {
    return _service.hasPermissionsLoaded();
  }

  static int getPermissionCount() {
    return _service.getPermissionCount();
  }
}
