import '../../environment_config/environment_config.dart';

class EndPoint {
  static const String platformBaseUrl =
      "https://gaongotha-platform-flsn.onrender.com";
  static String get appBaseUrl => EnvironmentConfiguration.baseUrlApi;

  /// ---------------------- AUTH MODULE ----------------------

  /// ---------------------- AUTH MODULE ----------------------
  static const String currentAppVersion = '1.0.0';
  static const String sendOtpUrl = "/auth/api/auth/request-otp-phoneNumber";
  static const String verifyOtpUrl = "/auth/api/auth/verifyOtp";
  static const String loginUrl = "/gaongotha/api/auth/login";
  static const String signupUrl = "/gaongotha/api/auth/signup";
  static const String refreshTokenUrl = "/auth/api/auth/refresh-token";

  static String registerUser(String clientId) =>
      "/auth/api/public/client/$clientId/invite-user";

  /// ---------------------- USER PROFILE MODULE ----------------------
  static String getUserProfile(String clientId, String userId) =>
      "/gaongotha/api/users/$userId";
  static String updateProfileInfo(String clientId, String userId) =>
      "/gaongotha/api/users/$userId";
  static const String uploadPhotoUrl = "/gaongotha/api/upload/photo";
  static const String uploadDocumentUrl = "/gaongotha/api/upload/document";
  static String uploadUserProfileImage(String userId) => uploadPhotoUrl;
  static String getClientDetailsUrl(String clientId) =>
      "/auth/api/clients/$clientId";

  /// ---------------------- FORGET PASSWORD MODULE ----------------------
  static String resetPasswordSendOtpUrl() =>
      "/auth/api/auth/request-password-reset";
  static String requestOtpUrl() => "/auth/api/auth/request-otp-phoneNumber";
  static String verifyPasswordResetOtpUrl() =>
      "/auth/api/auth/verify-password-reset-otp";
  static String changePasswordUrl() =>
      "/auth/api/auth/reset-password";
  /// ---------------------- TRADES MODULE ----------------------
  static const String tradesUrl = "/gaongotha/api/trades";
  static String tradeByIdUrl(String tradeId) => "/gaongotha/api/trades/$tradeId";
  static String saveTradeUrl(String tradeId) => "/gaongotha/api/trades/$tradeId/save";
  static const String savedTradesUrl = "/gaongotha/api/trades/saved";
  static const String bookTradesUrl = "/gaongotha/api/book-trades";
  static String tradeUpdatesUrl(String tradeId) => "/gaongotha/api/trades/$tradeId/updates";
  static const String uploadVideoUrl = "/gaongotha/api/upload/video";
  static const String postUpdate = uploadPhotoUrl;

  /// ---------------------- CATEGORIES MODULE ----------------------
  static const String categoriesUrl = "/gaongotha/api/categories";

  /// ---------------------- FARMERS MODULE ----------------------
  static const String farmersUrl = "/gaongotha/api/farmers";
  static String farmerDetailsUrl(String farmerId) => "/gaongotha/api/farmers/$farmerId";
  static const String fpcsUrl = "/gaongotha/api/fpc";
  static String fpcDetailsUrl(String fpcId) => "/gaongotha/api/fpc/$fpcId";
  static String fpcRatingsUrl(String fpcId) => "/gaongotha/api/fpcs/$fpcId/ratings";
  static const String postFarmerRatingUrl = "/gaongotha/api/farmer-ratings";
  static const String postFpcRatingUrl = "/gaongotha/api/fpc-ratings";
  static const String adminDashboardStatsUrl = "/gaongotha/api/users/stats/dashboard";

  /// ---------------------- ADMIN DASHBOARD MODULE ----------------------
  static const String adminRecentActivitiesUrl = "/gaongotha/api/users/activity/recent?page=1&limit=20";
  static const String adminAuditLogsUrl = "/gaongotha/api/admin/audit-logs";
  static const String adminProductsUrl = "/gaongotha/api/admin/products";
  static const String adminOrdersUrl = "/gaongotha/api/admin/orders";
  static const String adminWithdrawalsUrl = "/gaongotha/api/admin/withdrawals";
  static String adminWithdrawalStatusUrl(String id) => "/gaongotha/api/admin/withdrawals/$id/status";
  static const String adminNotificationsUrl = "/gaongotha/api/admin/notifications";
  static const String allUsersUrl = "/gaongotha/api/users";
}
