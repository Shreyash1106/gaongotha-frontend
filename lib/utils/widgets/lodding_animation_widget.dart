import 'package:flutter/material.dart';

class LoddingAnimationWidget extends StatelessWidget {
  const LoddingAnimationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}
