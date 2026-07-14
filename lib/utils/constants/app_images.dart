class AppImages {
  AppImages._();

  static const String greenCheckIcon =
      "assets/images/icons/actions/green_check_icon.svg";
  // ==================== BASE PATHS ====================
  static const String _base = "assets/images";
  static const String emptyCartImage = "$_base/empty_cart_image.png";

  /// Splash screen icon
  static const String splashIcon = "$_base/Splash_screen.jpg";
}

// ==================== NAVIGATION ====================
/// Navigation-related images
class AppImagesNavigation {
  AppImagesNavigation._();

  static const String _navigation = "assets/images/navigation";
  static const String productIcon = "$_navigation/bottom_nav/product_icon.svg";
  static const String paymentIcon = "$_navigation/bottom_nav/payment_icon.svg";
  static const String profileIcon = "$_navigation/bottom_nav/profile_icon.svg";
  static const String orderIcon = "$_navigation/bottom_nav/order_icon.svg";
  static const String referIcon = "$_navigation/bottom_nav/refer_icon.svg";
  static const String quotationIcon =
      "$_navigation/bottom_nav/quotation_icon.svg";

  /// Bottom navigation bar icons (6 icons)
  static const List<String> bottomNavIcons = [
    "$_navigation/bottom_nav/home_icon.svg",
  ];

  /// Job details navigation bar icons (8 icons)
  static const List<String> jobDetailsNavIcons = [
    "$_navigation/job_details_nav/job_details_icon1.svg",
  ];
}

// ==================== ICONS - ACTIONS ====================
/// Action-related icons (add, edit, delete, etc.)
class AppImagesIconsActions {
  AppImagesIconsActions._();

  static const String _iconsActions = "assets/images/icons/actions";
  static const String add = "$_iconsActions/add.svg";
  static const String addPrimary = "$_iconsActions/primary.svg";
  static const String download = "$_iconsActions/download_icon.svg";
  static const String settings = "$_iconsActions/settings_icon.svg";
  static const String help = "$_iconsActions/help_icon.svg";
  static const String appbarMenu = "$_iconsActions/appbar_menu_icon.svg";
}

// ==================== ICONS - ARROWS ====================
/// Arrow and direction icons
class AppImagesIconsArrows {
  AppImagesIconsArrows._();

  static const String _iconsArrows = "assets/images/icons/arrows";
  static const String back = "$_iconsArrows/back_arrow_icon.svg";
  static const String next = "$_iconsArrows/next_arrow_icon.svg";
  static const String right = "$_iconsArrows/right_arrow_icon.svg";
}

// ==================== ICONS - STATUS ====================
class AppImagesIconsStatus {
  AppImagesIconsStatus._();

  static const String _iconsStatus = "assets/images/icons/status";
  static const String pending = "$_iconsStatus/pending_icon.svg";
  static const String notificationRed =
      "$_iconsStatus/notification_red_icon.svg";
  static const String unionCancel = "$_iconsStatus/union_cancle_icon.svg";
}

// ==================== ICONS - MISCELLANEOUS ====================
class AppImagesIconsMisc {
  AppImagesIconsMisc._();

  static const String _iconsMisc = "assets/images/icons/misc";
  static const String barGraph = "$_iconsMisc/bar_graph_icon.svg";
}

// ==================== ILLUSTRATIONS ====================
class AppImagesIllustrations {
  AppImagesIllustrations._();
  static const String _illustrations = "assets/images/illustrations";

  static const String boyGirlWithLaptop =
      "$_illustrations/boygirl_with_laptop_image.png";

  static const String signInBackground =
      "$_illustrations/signin_background.svg";
}

// ==================== BACKGROUNDS ====================
/// Background images
class AppImagesBackgrounds {
  AppImagesBackgrounds._();

  static const String _backgrounds = "assets/images/backgrounds";
  static const String cardBackground = "$_backgrounds/card_background.png";
  static const String noConnectionImage = "$_backgrounds/no_connection.svg";
}

// ==================== DASHBOARD ====================
/// Dashboard-specific icons
class AppImagesDashboard {
  AppImagesDashboard._();

  static const String _dashboard = "assets/images/dashboard";
  static const String leftArrow = "$_dashboard/left_arrow.svg";
  static const String blueDot = "$_dashboard/blue_dot.svg";
}

// ==================== TOAST / SNACKBAR ====================
/// Toast and snackbar icons
class AppImagesToast {
  AppImagesToast._();

  static const String _toast = "assets/images/toast";
  static const String success = "$_toast/success_toast.svg";
  static const String successLead = "$_toast/success_toast.svg";
  static const String error = "$_toast/error_toast_icon.svg";
  static const String warning =
      "assets/images/icons/status/action_required.svg";
  static const String message = "$_toast/snackbar_message_icon.svg";
  static const String greenBubbles = "$_toast/green_bubbles.svg";
}
