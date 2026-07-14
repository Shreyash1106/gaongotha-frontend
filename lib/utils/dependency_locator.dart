import 'package:get_it/get_it.dart';
import '../core/services/permission_service.dart';
import 'networks/app_interceptor.dart';
import 'networks/end_point.dart';
import 'networks/network_service.dart';
import '../features/phone_no_login/repo/send_otp_repo.dart';
import '../features/phone_no_login/repo/verify_otp_repo.dart';

GetIt getIt = GetIt.instance;
void initDependencyLocator() {
  getIt
    ..registerLazySingleton<AppInterceptor>(
      () => AppInterceptor(EndPoint.appBaseUrl),
    )
    ..registerLazySingleton<NetworkService>(() => NetworkService())
    ..registerLazySingleton<SendOtpRepo>(
      () => SendOtpRepoImpl(service: getIt()),
    )
    ..registerLazySingleton<VerifyOtpRepo>(
      () => VerifyOtpRepoImpl(service: getIt()),
    )
    ..registerLazySingleton<PermissionService>(() => PermissionService());
}
