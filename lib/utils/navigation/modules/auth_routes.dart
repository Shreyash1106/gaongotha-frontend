import 'package:go_router/go_router.dart';
import '../../../features/home/view/home_screen.dart';
import '../../../features/splash/view/splash_screen.dart';
import '../../../features/admin_dashboard/view/admin_dashboard_screen.dart';
import '../../../features/onboarding/view/onboarding_screen.dart';
import '../../../features/auth_buyer/view/buyer_sign_in_screen.dart';
import '../../../features/auth_buyer/view/verify_otp_screen.dart';
import '../../../features/auth_buyer/view/personal_details_screen.dart';
import '../../../features/auth_buyer/view/contact_details_screen.dart';
import '../../../features/auth_buyer/view/aadhaar_verification_screen.dart';
import '../../../features/auth_partner/view/partner_sign_in_screen.dart';
import '../../../features/auth_partner/view/join_as_partner_screen.dart';
import '../../../features/auth_partner/view/farmer_partner_signup_screen.dart';
import '../../../features/auth_partner/view/fpc_signup_screen.dart';
import '../../../features/auth_partner/view/application_submitted_screen.dart';
import '../../../features/forget_password/view/forgot_mobile_screen.dart';
import '../../../features/forget_password/view/forget_password_send_otp_screen.dart';
import '../../../features/forget_password/view/change_password_screen.dart';
import '../app_routes.dart';
import '../route_config.dart';

class AuthRouteModule extends RouteModule {
  @override
  String get moduleName => 'Authentication';

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: AppRoutes.root,
      name: 'root',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AuthRoutes.splash,
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AuthRoutes.home,
      name: 'home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: AuthRoutes.onboarding,
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: AuthRoutes.buyerSignIn,
      name: 'buyer-sign-in',
      builder: (context, state) => const BuyerSignInScreen(),
    ),
    GoRoute(
      path: AuthRoutes.verifyOtp,
      name: 'verify-otp',
      builder: (context, state) => const VerifyOtpScreen(),
    ),
    GoRoute(
      path: AuthRoutes.personalDetails,
      name: 'personal-details',
      builder: (context, state) => const PersonalDetailsScreen(),
    ),
    GoRoute(
      path: AuthRoutes.contactDetails,
      name: 'contact-details',
      builder: (context, state) => const ContactDetailsScreen(),
    ),
    GoRoute(
      path: AuthRoutes.aadhaarVerification,
      name: 'aadhaar-verification',
      builder: (context, state) => const AadhaarVerificationScreen(),
    ),
    GoRoute(
      path: AuthRoutes.partnerSignIn,
      name: 'partner-sign-in',
      builder: (context, state) => const PartnerSignInScreen(),
    ),
    GoRoute(
      path: AuthRoutes.joinAsPartner,
      name: 'join-as-partner',
      builder: (context, state) => const JoinAsPartnerScreen(),
    ),
    GoRoute(
      path: AuthRoutes.farmerPartnerSignup,
      name: 'farmer-partner-signup',
      builder: (context, state) => const FarmerPartnerSignupScreen(),
    ),
    GoRoute(
      path: AuthRoutes.fpcSignup,
      name: 'fpc-signup',
      builder: (context, state) => const FpcSignupScreen(),
    ),
    GoRoute(
      path: AuthRoutes.applicationSubmitted,
      name: 'application-submitted',
      builder: (context, state) => const ApplicationSubmittedScreen(),
    ),
    GoRoute(
      path: AuthRoutes.adminDashboard,
      name: 'admin-dashboard',
      builder: (context, state) => const AdminDashboardScreen(),
    ),
    GoRoute(
      path: AuthRoutes.forgetPassword,
      name: 'forget-password',
      builder: (context, state) => const ForgotMobileScreen(),
    ),
    GoRoute(
      path: AuthRoutes.forgetPasswordSendOtp,
      name: 'forget-password-otp',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>?;
        return ForgetPasswordSendOtpScreen(data: data);
      },
    ),
    GoRoute(
      path: AuthRoutes.changePassword,
      name: 'change-password',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>?;
        return ChangePasswordScreen(
          token: data?['token']?.toString(),
          phone: data?['phone']?.toString(),
        );
      },
    ),
  ];
}
