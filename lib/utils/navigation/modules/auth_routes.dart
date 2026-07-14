import 'package:mw_clothing_app/features/phone_no_login/view/otp_varification.dart';
import 'package:mw_clothing_app/features/phone_no_login/view/phone_no_screen.dart';
import 'package:mw_clothing_app/features/profile/controller/profile_controller.dart';
import 'package:mw_clothing_app/features/signin/controller/register_controller.dart';
import 'package:mw_clothing_app/features/signin/view/register_screen.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import '../../../features/forget_password/controller/change_password_controller.dart';
import '../../../features/forget_password/controller/forget_password_controller.dart';
import '../../../features/forget_password/view/change_password_screen.dart';
import '../../../features/forget_password/view/forget_password_send_otp_screen.dart';
import '../../../features/phone_no_login/controller/otp_controller.dart';
import '../../../features/phone_no_login/controller/phone_no_controller.dart';
import '../../../features/profile/view/profile_screen.dart';
import '../../../features/signin/controller/signin_controller.dart';
import '../../../features/signin/view/signin_screen.dart';
import '../../../features/splash/view/splash_screen.dart';
import '../app_routes.dart';
import '../route_config.dart';

class AuthRouteModule extends RouteModule {
  @override
  String get moduleName => 'Authentication';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: AuthRoutes.splash,
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AuthRoutes.signin,
      name: 'signin',
      pageBuilder: (context, state) {
        Get.lazyPut<SigninController>(() => SigninController());
        return RouteTransitions.fade(const SignInScreen());
      },
    ),
    GoRoute(
      path: AuthRoutes.register,
      name: 'register-screen',
      pageBuilder: (context, state) {
        Get.lazyPut<RegisterController>(() => RegisterController());
        return RouteTransitions.fade(RegistrationScreen());
      },
    ),
    GoRoute(
      path: AppRoutes.profile,
      name: 'profile',
      pageBuilder: (context, state) {
        Get.lazyPut(() => ProfileController());
        return RouteTransitions.fade(const ProfileScreen());
      },
    ),
    GoRoute(
      path: AuthRoutes.phoneNoScreen,
      name: 'phoneNoScreen',
      pageBuilder: (context, state) {
        Get.lazyPut(() => PhoneController());
        return RouteTransitions.fade(const PhoneNoScreen());
      },
    ),
    GoRoute(
      path: AuthRoutes.otpVerificationScreen,
      name: 'otpVerificationScreen',
      pageBuilder: (context, state) {
        final phoneNumber = state.extra as String?;
        Get.lazyPut(() => OtpController());
        return RouteTransitions.fade(
          OtpVerificationScreen(phoneNumber: phoneNumber ?? ""),
        );
      },
    ),
    GoRoute(
      path: AuthRoutes.forgetPassword,
      name: 'forgetPassword',
      pageBuilder: (context, state) {
        final data = state.extra as Map<String, dynamic>?;
        Get.lazyPut(() => ForgetPasswordController());
        return RouteTransitions.fade(
            ForgetPasswordSendOtpScreen(data: data));
      },
    ),
    GoRoute(
      path: AuthRoutes.changePassword,
      name: 'changePassword',
      pageBuilder: (context, state) {
        final data = state.extra as Map<String, dynamic>?;
        final token = data?['token'];
        final phone = data?['phone'];
        Get.lazyPut(() => ChangePasswordController());
        return RouteTransitions.fade(
            ChangePasswordScreen(token: token, phone: phone));
      },
    ),
  ];
}
