import 'package:flutter/material.dart';

Widget buildNetworkImage({
  required String url,
  required BoxFit fit,
  double? width,
  double? height,
  required Widget Function(BuildContext, Object, StackTrace?) errorBuilder,
}) {
  return Image.network(
    url,
    fit: fit,
    width: width,
    height: height,
    errorBuilder: errorBuilder,
    loadingBuilder: (context, child, loadingProgress) {
      if (loadingProgress == null) return child;
      return Container(
        width: width ?? double.infinity,
        height: height ?? 140,
        color: const Color(0xFFF3F4F6),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF10B981)),
          ),
        ),
      );
    },
  );
}
