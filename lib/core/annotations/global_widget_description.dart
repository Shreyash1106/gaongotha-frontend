// ignore_for_file: constant_identifier_names

typedef GlobalWidgetTypeToRefer = GlobalWidget;

class GlobalWidgetDescription {
  final String usage;
  final String? figmaUrl;
  final GlobalWidgetTypeToRefer widgetType;

  final String uniqueKey;

  const GlobalWidgetDescription({
    required this.usage,
    required this.uniqueKey,
    required this.widgetType,
    this.figmaUrl,
  });
}

enum GlobalWidget {
 BottomNavBar,
 ParentBgWidget,
 HomeBgWidget,
 hcAppBarWidget,
 HcCustomDrawer,
 JobDetailsBottomNavigationWidget
}
