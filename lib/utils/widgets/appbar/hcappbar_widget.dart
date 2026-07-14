import 'package:mw_clothing_app/utils/extension/sized_box_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart'; 
import '../../../core/annotations/global_widget_description.dart';
import '../../../core/annotations/verified.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';
import '../../constants/local_storage_key_strings.dart';

@GlobalWidgetDescription(
  usage: 'This widget defines the primary custom app bar used across the entire V4 mobile application. '
         'It provides a consistent header with title, profile image, search bar, and optional action buttons '
         'to maintain a unified user experience.',
  uniqueKey: 'hc_appbar_widget',
  widgetType: GlobalWidget.hcAppBarWidget,
  figmaUrl: 'https://www.figma.com/design/IuxIce9Bz64PFdNM1KhRJX/V4-Mobile-%F0%9F%93%B1?node-id=863-19322&t=BUHtZ4VMVnbYyKPV-0',
)

@Verified(
  comments: 'UI verified with the latest Figma design and tested on both Android and iOS builds.',
  responsibility: Developer.jalindarJagtap,
  veriefiedBy: Developer.jalindarJagtap,
  impediments: 'Need to verify gradient colors and typography alignment for dark mode in the next sprint.',
  changeLogs: [
    ChangeLog(
      madeBy: Developer.jalindarJagtap,
      reason: 'Initial implementation of HcAppBar widget',
      description: 'Created a reusable app bar widget with SVG background, search functionality, '
                   'and optional filter/add buttons. Integrated with theming and consistent across all app modules.',
    ),
  ],
)
class HCAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subTitle;
  final String? profileImage;
  final bool showMenuIcon;
  final bool showFilterButton;
  final bool showAddButton;
  final bool showSearchBar;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  final VoidCallback? onFilterPressed;
  final VoidCallback? onAddPressed;
  final VoidCallback? onProfilePressed;
  final VoidCallback? onMenuPressed;
  final double? cardHeight;
  final bool showBackarrow;

  const HCAppBarWidget({
    super.key,
    required this.title,
    this.subTitle,
    this.profileImage,
    this.showMenuIcon = false,
    this.showFilterButton = true,
    this.showAddButton = false,
    this.showSearchBar = true,
    this.onFilterPressed,
    this.onAddPressed,
    this.onProfilePressed,
    this.onMenuPressed,
    required this.searchController,
    required this.onSearchChanged,
    this.cardHeight = 135,
    this.showBackarrow= false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(30),
      ),
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            height: MediaQuery.of(context).padding.top + (cardHeight ?? 0),
            child: Image.asset(
              AppImagesBackgrounds.cardBackground,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding:  EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 8, 20, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          if (showMenuIcon)
                            GestureDetector(
                              onTap: onMenuPressed,
                              child: SvgPicture.asset(
                                AppImagesIconsActions.appbarMenu,
                              ),
                            ),
                          if (showMenuIcon) 12.width,
                          if(showBackarrow) InkWell(
                              onTap: () {
                                LocalStorageKeyStrings.appNavKey.currentContext!.pop();
                              },
                              child: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: AppColors.white,
                                size: 25,
                              ),
                            ),
                          if(showBackarrow) 8.width,
                          Expanded(
                            child: Text(
                              title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    12.width,
                    GestureDetector(
                      onTap: onProfilePressed,
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white,
                        backgroundImage: NetworkImage(
                          profileImage?.isNotEmpty == true
                              ? profileImage!
                              : 'https://static.vecteezy.com/system/resources/previews/036/594/092/non_2x/man-empty-avatar-photo-placeholder-for-social-networks-resumes-forums-and-dating-sites-male-and-female-no-photo-images-for-unfilled-user-profile-free-vector.jpg',
                        ),
                      ),
                    ),
                  ],
                ),
                // Subtitle (if exists)
                if (subTitle?.isNotEmpty ?? false) ...[
                  8.height,
                  Text(
                    subTitle ?? "",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ] else
                  20.height,
                buildSearchFilterAddRow(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSearchFilterAddRow(BuildContext context) {
    return Row(
      children: [
        // Search Bar
        if (showSearchBar)
          Expanded(
            child: Container(
              height: 42,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: TextField(
                controller: searchController,
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search',
                  hintStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[400],
                    fontSize: 16,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.grey[400],
                    size: 20,
                  ),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: searchController,
                    builder: (context, value, child) {
                      if (value.text.isEmpty) return const SizedBox.shrink();
                      return IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          onSearchChanged('');
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        color: Colors.grey[400],
                        iconSize: 20,
                      );
                    },
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
        if (showSearchBar) 12.width,
        // Filter Button
        if (showFilterButton)
          GestureDetector(
            onTap: onFilterPressed,
            child: Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFF9800),
                    Color(0xFFFF6F00),
                  ],
                ),
                borderRadius: BorderRadius.all(Radius.circular(14)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: SvgPicture.asset(
                  AppImagesIconsMisc.barGraph,
                  colorFilter: const ColorFilter.mode(
                    AppColors.white,
                    BlendMode.srcIn,
                  ),
                  height: 24,
                  width: 24,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        if (showFilterButton) 12.width,
        // Add Button
        if (showAddButton)
          GestureDetector(
            onTap: onAddPressed,
            child: Container(
              width: 45,
              height: 45,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF2196F3),
                    Color(0xFF1976D2),
                  ],
                ),
                borderRadius: BorderRadius.all(Radius.circular(14)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x26000000), // Colors.black with 0.15 opacity
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: SvgPicture.asset(
                  AppImagesIconsActions.addPrimary,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(180);
}