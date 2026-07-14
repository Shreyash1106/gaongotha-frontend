import 'package:flutter/material.dart';

class AppLottieLoader extends StatelessWidget {
  const AppLottieLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 160,
      height: 160,
      child: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
