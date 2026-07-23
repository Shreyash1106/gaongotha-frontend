import 'package:get_storage/get_storage.dart';
import '../constants/local_storage_key_strings.dart';

/// Base class for all route configurations
/// This provides type-safe route management with parameters
abstract class RouteConfig {
  const RouteConfig();

  /// The route path
  String get path;

  /// The route name (used for navigation)
  String get name;
}

/// Authentication related routes
class AuthRoutes {
  AuthRoutes._();

  static const String splash = '/splash';
  static const String signin = '/signin';
  static const String home = '/home';
  static const String register = '/register-screen';
  static const String product = '/product';
  static const String order = '/order';
  static const String chat = '/chat';
  static const String payment = '/payment';
  static const String paymentStatus = '/payment-status';
  static const String selectPaymentMethod = '/select-payment-method';
  static const String paymentRedirect = '/payment-redirect';
  static const String profile = '/profile';
  static const String orderDetail = '/order-detail';
  static const String productDetails = '/product-details';
  static const String myCart = '/my-cart';
  static const String notification = '/notification';
  static const String orderHistory = '/order-history';
  static const String readNotification = '/read-notification';
  static const String phoneNoScreen = '/send-otp';
  static const String otpVerificationScreen = '/otp-verify';
  static const String selectGroupScreen = '/select-group';
  static const String requestDetailsList = '/request-details-list';
  static const String requestDetails = '/request-details';
  static const String forgetPassword = '/forget-password';
  static const String forgetPasswordSendOtp = '/forget-password-otp';
  static const String changePassword = '/change-password';
  static const String categoryProducts = '/category-products';
  static const String referEarn = '/refer-earn';

  // New Onboarding & MVVM Auth routes
  static const String onboarding = '/onboarding';
  static const String buyerSignIn = '/buyer-sign-in';
  static const String verifyOtp = '/verify-otp';
  static const String personalDetails = '/personal-details';
  static const String contactDetails = '/contact-details';
  static const String aadhaarVerification = '/aadhaar-verification';
  static const String partnerSignIn = '/partner-sign-in';
  static const String joinAsPartner = '/join-as-partner';
  static const String farmerPartnerSignup = '/farmer-partner-signup';
  static const String fpcSignup = '/fpc-signup';
  static const String applicationSubmitted = '/application-submitted';
  static const String adminDashboard = '/admin-dashboard';
}


/// Main AppRoutes class that aggregates all routes
/// This is the single source of truth for all application routes
class AppRoutes {
  AppRoutes._();

  // Root route
  static const String root = '/';

  // Auth routes
  static final auth = AuthRoutes;

  /// Get all auth-free routes (routes that don't require authentication)
  static Set<String> get authFreeRoutes => {
    AuthRoutes.splash,
    AuthRoutes.signin,
    AuthRoutes.register,
    AuthRoutes.product,
    AuthRoutes.order,
    AuthRoutes.chat,
    AuthRoutes.payment,
    AuthRoutes.paymentStatus,
    AuthRoutes.selectPaymentMethod,
    AuthRoutes.profile,
    AuthRoutes.orderDetail,
    AuthRoutes.paymentRedirect,
    AuthRoutes.phoneNoScreen,
    AuthRoutes.otpVerificationScreen,
    AuthRoutes.selectGroupScreen,
    AuthRoutes.requestDetailsList,
    AuthRoutes.requestDetails,
    AuthRoutes.forgetPassword,
    AuthRoutes.forgetPasswordSendOtp,
    AuthRoutes.changePassword,
    AuthRoutes.categoryProducts,
    AuthRoutes.referEarn,
    AuthRoutes.onboarding,
    AuthRoutes.buyerSignIn,
    AuthRoutes.verifyOtp,
    AuthRoutes.personalDetails,
    AuthRoutes.contactDetails,
    AuthRoutes.aadhaarVerification,
    AuthRoutes.partnerSignIn,
    AuthRoutes.joinAsPartner,
    AuthRoutes.farmerPartnerSignup,
    AuthRoutes.fpcSignup,
    AuthRoutes.applicationSubmitted,
    AppRoutes.marketplace,
    AppRoutes.tradeDetail,
    AppRoutes.bookingClosingSoon,
    AppRoutes.forwardPurchaseAgreement,
    AppRoutes.paymentScreen,
    AppRoutes.tradeBookedSuccess,
    AppRoutes.myTrades,
    AppRoutes.manageTradeDeal,
    AppRoutes.postUpdate,
    AppRoutes.fpcDashboard,
    AppRoutes.farmerPartnerDashboard,
    AppRoutes.createTrade,
    AppRoutes.adminDashboard,
    noConnectionScreen,
  };

  /// Get all available routes
  static Set<String> get routes => {
    root,
    AuthRoutes.splash,
    AuthRoutes.signin,
    AuthRoutes.home,
    AuthRoutes.register,
    AuthRoutes.product,
    AuthRoutes.order,
    AuthRoutes.chat,
    AuthRoutes.payment,
    AuthRoutes.paymentStatus,
    AuthRoutes.selectPaymentMethod,
    AuthRoutes.profile,
    AuthRoutes.orderDetail,
    AuthRoutes.paymentRedirect,
    AuthRoutes.phoneNoScreen,
    AuthRoutes.otpVerificationScreen,
    AuthRoutes.selectGroupScreen,
    AuthRoutes.requestDetailsList,
    AuthRoutes.requestDetails,
    AuthRoutes.forgetPassword,
    AuthRoutes.forgetPasswordSendOtp,
    AuthRoutes.changePassword,
    AuthRoutes.categoryProducts,
    AuthRoutes.referEarn,
    AuthRoutes.onboarding,
    AuthRoutes.buyerSignIn,
    AuthRoutes.verifyOtp,
    AuthRoutes.personalDetails,
    AuthRoutes.contactDetails,
    AuthRoutes.aadhaarVerification,
    AuthRoutes.partnerSignIn,
    AuthRoutes.joinAsPartner,
    AuthRoutes.farmerPartnerSignup,
    AuthRoutes.fpcSignup,
    AuthRoutes.applicationSubmitted,
    AppRoutes.marketplace,
    AppRoutes.tradeDetail,
    AppRoutes.bookingClosingSoon,
    AppRoutes.forwardPurchaseAgreement,
    AppRoutes.paymentScreen,
    AppRoutes.tradeBookedSuccess,
    AppRoutes.myTrades,
    AppRoutes.manageTradeDeal,
    AppRoutes.postUpdate,
    AppRoutes.fpcDashboard,
    AppRoutes.farmerPartnerDashboard,
    AppRoutes.createTrade,
    AppRoutes.adminDashboard,
    noConnectionScreen,
  };

  /// Check if a route requires authentication
  static bool requiresAuth(String path) {
    return !authFreeRoutes.contains(path);
  }

  static const String selectPaymentMethod = AuthRoutes.selectPaymentMethod;
  static const String profile = '/profile';
  static const String myCart = '/my-cart';
  static const String referEarn = '/refer-earn';
  static const String noConnectionScreen = '/no-connection-screen';

  // Shortcuts for New Onboarding & Auth routes
  static const String home = AuthRoutes.home;
  static const String onboarding = AuthRoutes.onboarding;

  /// @deprecated Use AppRoutes.signin instead
  static const String signinScreen = AuthRoutes.signin;

  /// @deprecated Use AppRoutes.home instead
  static const String homeScreen = AuthRoutes.home;

  /// @deprecated Use AppRoutes.register instead
  static const String registerScreen = AuthRoutes.register;

  static const String buyerSignIn = AuthRoutes.buyerSignIn;
  static const String verifyOtp = AuthRoutes.verifyOtp;
  static const String forgetPassword = AuthRoutes.forgetPassword;
  static const String forgetPasswordSendOtp = AuthRoutes.forgetPasswordSendOtp;
  static const String changePassword = AuthRoutes.changePassword;
  static const String personalDetails = AuthRoutes.personalDetails;
  static const String contactDetails = AuthRoutes.contactDetails;
  static const String aadhaarVerification = AuthRoutes.aadhaarVerification;
  static const String partnerSignIn = AuthRoutes.partnerSignIn;
  static const String joinAsPartner = AuthRoutes.joinAsPartner;
  static const String farmerPartnerSignup = AuthRoutes.farmerPartnerSignup;
  static const String fpcSignup = AuthRoutes.fpcSignup;
  static const String applicationSubmitted = AuthRoutes.applicationSubmitted;

  // Next-phase Role Dashboards & Marketplace & Booking/Trade routes
  static const String marketplace = '/marketplace';
  static const String tradeDetail = '/trade-detail';
  static const String bookingClosingSoon = '/booking-closing-soon';
  static const String forwardPurchaseAgreement = '/forward-purchase-agreement';
  static const String paymentScreen = '/payment-screen';
  static const String tradeBookedSuccess = '/trade-booked-success';
  static const String myTrades = '/my-trades';
  static const String manageTradeDeal = '/manage-trade-deal';
  static const String postUpdate = '/post-update';
  static const String fpcDashboard = '/fpc-dashboard';
  static const String farmerPartnerDashboard = '/farmer-partner-dashboard';
  static const String createTrade = '/create-trade';
  static const String fpcProfile = '/fpc-profile';
  static const String farmerProfile = '/farmer-profile';
  static const String language = '/language';
  static const String writeReview = '/write-review';
  static const String adminDashboard = AuthRoutes.adminDashboard;

  static String getRoleBasedHomeRoute() {
    final storage = GetStorage();
    final userType = (storage.read('userType') ?? storage.read(LocalStorageKeyStrings.userType) ?? '').toString().toLowerCase();
    final roleId = (storage.read('role_id') ?? storage.read(LocalStorageKeyStrings.roleId) ?? '').toString().toLowerCase();
    final roleName = (storage.read('role_name') ?? storage.read('roleName') ?? '').toString().toLowerCase();

    if (userType == 'admin' || roleName == 'admin' || roleName == 'superadmin' || roleId == '52b976a1-9833-4bfb-8f0b-d4a79a09d494') {
      return AppRoutes.adminDashboard;
    }
    return AppRoutes.home;
  }
}
