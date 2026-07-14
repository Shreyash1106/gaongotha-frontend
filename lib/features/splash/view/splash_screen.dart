import 'package:mw_clothing_app/utils/constants/app_images.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashController>(
      init: SplashController(),
      builder: (controller) {
        controller.setContext(context);
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SizedBox.expand(
            child: Image.asset(
              AppImages.splashIcon,
              fit: BoxFit.cover,
            ),
          ),
        );
      },
    );
  }
}
