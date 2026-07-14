import 'package:mw_clothing_app/utils/constants/local_storage_key_strings.dart';
import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_colors.dart';
import '../navigation/app_routes.dart';
import 'account_required_dialog.dart';

class ParentBgWidget extends StatelessWidget {
  final Widget child;
  final String title;
  final bool showBackArrow;
  final bool showNotification;
  final bool showAddIcon;
  final bool showProfileIcon;
  final bool showShoppingIcon;
  final bool showHistoryIcon;
  final bool showListIcon;
  final VoidCallback? onBackPressed;
  final VoidCallback? onNotificationPressed;
  final VoidCallback? onAddPressed;
  final VoidCallback? onProfilePressed;
  final VoidCallback? onShoppingPressed;
  final VoidCallback? onHistoryPressed;
  final VoidCallback? onListIconPressed;
  final int? cartItemCount;
  final bool enableBottomSafeArea;
  final Widget? suffixWidget;
  final bool showClearChat;
  final VoidCallback? onClearChatPressed;
  final IconData? icon;
  final IconData? icon2;
  final List<Color>? gradientColors;

  const ParentBgWidget({
    super.key,
    required this.child,
    this.title = "",
    this.showBackArrow = false,
    this.showNotification = false,
    this.showAddIcon = false,
    this.showProfileIcon = false,
    this.showShoppingIcon = false,
    this.onBackPressed,
    this.onNotificationPressed,
    this.onAddPressed,
    this.onProfilePressed,
    this.onShoppingPressed,
    this.onHistoryPressed,
    this.cartItemCount,
    this.showHistoryIcon = false,
    this.showListIcon = false,
    this.onListIconPressed,
    this.enableBottomSafeArea = true,
    this.suffixWidget,
    this.showClearChat = false,
    this.onClearChatPressed,
    this.icon,
    this.icon2,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors ?? const [
            AppColors.gradientTopBlue, // top light blue
            AppColors.gradientMiddleWhite, // middle soft white
            AppColors.gradientBottomWhite, // bottom white
          ],
        ),
      ),
      child: SafeArea(
        bottom: enableBottomSafeArea,
        child: Column(
          children: [
            if (title.isNotEmpty ||
                showBackArrow ||
                showNotification ||
                showAddIcon ||
                showProfileIcon ||
                showShoppingIcon ||
                showHistoryIcon ||
                showListIcon ||
                showClearChat ||
                suffixWidget != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    if (showBackArrow)
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: AppColors.closeIconColor,
                        ),
                        onPressed:
                            onBackPressed ??
                            () => LocalStorageKeyStrings.appNavKey.currentState
                                ?.pop(),
                      )
                    else
                      16.width,
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          color: AppColors.textColor,
                        ),
                        textAlign: TextAlign.start,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showAddIcon)
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: AppColors.tealBlue,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: InkWell(
                              onTap: onAddPressed,
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.all(7),
                                child: Icon(
                                  icon2 ?? Icons.add,
                                  color: AppColors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),

                        if (showShoppingIcon)
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: AppColors.bottomNavColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: InkWell(
                              onTap: () async {
                                if (onShoppingPressed != null) {
                                  onShoppingPressed!();
                                } else {
                                  await LocalStorageKeyStrings.appNavKey
                                      .currentContext
                                      ?.push(AppRoutes.myCart);
                                }
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.all(7),
                                child: Icon(
                                  Icons.shopping_cart_outlined,
                                  color: AppColors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),

                        if (showNotification)
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: AppColors.bottomNavColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: InkWell(
                              onTap: () async {
                                if (onNotificationPressed != null) {
                                  onNotificationPressed!();
                                } else {
                                  await LocalStorageKeyStrings
                                      .appNavKey
                                      .currentContext
                                      ?.push(AuthRoutes.notification);
                                }
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(
                                padding: EdgeInsets.all(7),
                                child: Icon(
                                  Icons.notifications_outlined,
                                  color: AppColors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),

                        if (showProfileIcon)
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: AppColors.bottomNavColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: InkWell(
                              onTap: () async {
                                final storage = GetStorage();
                                final bool isGuest = storage.read(LocalStorageKeyStrings.userType) == 'guest';
                                if (isGuest) {
                                  showAccountRequiredDialog(
                                    context,
                                    onConfirm: () {
                                      storage.write('reg_redirect_index', 3);
                                      LocalStorageKeyStrings.appNavKey.currentContext?.push(AuthRoutes.register);
                                    },
                                  );
                                  return;
                                }

                                if (onProfilePressed != null) {
                                  onProfilePressed!();
                                } else {
                                  await LocalStorageKeyStrings.appNavKey
                                      .currentContext
                                      ?.push(AppRoutes.profile);
                                }
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: Padding(
                                padding: const EdgeInsets.all(7),
                                child: Icon(
                                  icon ?? Icons.person_outline,
                                  color: AppColors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        if (showHistoryIcon)
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: AppColors.tealBlue,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: InkWell(
                              onTap: onHistoryPressed,
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(
                                padding: EdgeInsets.all(7),
                                child: Icon(
                                  Icons.history,
                                  color: AppColors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        if (showListIcon)
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: AppColors.tealBlue,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: InkWell(
                              onTap: onListIconPressed,
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(
                                padding: EdgeInsets.all(7),
                                child: Icon(
                                  Icons.library_books_outlined,
                                  color: AppColors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),

                        if (showClearChat)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              onTap: onClearChatPressed,
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.textColor.withValues(alpha: 0.1),
                                  ),
                                ),
                                child: Text(
                                  "CLEAR CHAT",
                                  style: Theme.of(context).textTheme.labelMedium
                                      ?.copyWith(
                                        color: AppColors.textColor,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11,
                                        letterSpacing: 0.5,
                                      ),
                                ),
                              ),
                            ),
                          ),

                        if (suffixWidget != null) suffixWidget!,
                        if (!showNotification &&
                            !showAddIcon &&
                            !showProfileIcon &&
                            !showShoppingIcon &&
                            !showListIcon &&
                            !showClearChat &&
                            suffixWidget == null)
                          48.width,
                      ],
                    ),
                  ],
                ),
              ),

            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
