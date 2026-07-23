import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() {
  Get.addTranslations({
    'en': {
      'hello': 'Hello',
    },
    'mr': {
      'hello': 'नमस्कार',
    }
  });

  Get.updateLocale(const Locale('mr'));
  print('Hello in Marathi: ${"hello".tr}');
}
