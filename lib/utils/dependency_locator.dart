import 'package:get_it/get_it.dart';
import 'package:get/get.dart';
import '../core/services/permission_service.dart';
import '../features/onboarding/repo/onboarding_repo.dart';
import '../features/onboarding/repo/onboarding_repo_impl.dart';
import '../features/onboarding/controller/onboarding_controller.dart';
import '../features/auth_buyer/repo/auth_buyer_repo.dart';
import '../features/auth_buyer/repo/auth_buyer_repo_impl.dart';
import '../features/auth_buyer/controller/auth_buyer_controller.dart';
import '../features/auth_partner/repo/auth_partner_repo.dart';
import '../features/auth_partner/repo/auth_partner_repo_impl.dart';
import '../features/auth_partner/controller/auth_partner_controller.dart';
import '../features/trades/repo/trade_repository.dart';
import '../features/trades/repo/trade_repository_impl.dart';
import '../features/trades/controller/trades_controller.dart';
import '../features/profile/controller/profile_controller.dart';
import '../features/admin_dashboard/repo/admin_dashboard_repo.dart';
import '../features/admin_dashboard/repo/admin_dashboard_repo_impl.dart';
import '../features/admin_dashboard/controller/admin_dashboard_controller.dart';
import 'networks/app_interceptor.dart';

import 'networks/end_point.dart';
import 'networks/network_service.dart';


GetIt getIt = GetIt.instance;
void initDependencyLocator() {
  getIt
    ..registerLazySingleton<AppInterceptor>(
      () => AppInterceptor(EndPoint.appBaseUrl),
    )
    ..registerLazySingleton<NetworkService>(() => NetworkService())
    ..registerLazySingleton<PermissionService>(() => PermissionService())
    ..registerLazySingleton<OnboardingRepo>(() => OnboardingRepoImpl())
    ..registerFactory<OnboardingController>(
      () => OnboardingController(repo: getIt<OnboardingRepo>()),
    )
    ..registerLazySingleton<AuthBuyerRepo>(() => AuthBuyerRepoImpl())
    ..registerFactory<AuthBuyerController>(
      () => AuthBuyerController(repo: getIt<AuthBuyerRepo>()),
    )
    ..registerLazySingleton<AuthPartnerRepo>(() => AuthPartnerRepoImpl())
    ..registerFactory<AuthPartnerController>(
      () => AuthPartnerController(repo: getIt<AuthPartnerRepo>()),
    )
    ..registerLazySingleton<TradeRepository>(() => TradeRepositoryImpl())
    ..registerLazySingleton<TradesController>(
      () => TradesController(repo: getIt<TradeRepository>()),
    )
    ..registerLazySingleton<AdminDashboardRepo>(() => AdminDashboardRepoImpl())
    ..registerFactory<AdminDashboardController>(
      () => AdminDashboardController(repo: getIt<AdminDashboardRepo>()),
    );

  Get.put(ProfileController(), permanent: true);
}


