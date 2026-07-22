import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();
  static final navigatorKey = GlobalKey<NavigatorState>();
  static const devBaseUrl = 'services-dev.thehirehqsandbox.com';

  static String getTimeBasedGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Good morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Good afternoon';
    } else if (hour >= 17 && hour < 22) {
      return 'Good evening';
    } else {
      return 'Good night';
    }
  }
}
