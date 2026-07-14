import 'package:flutter/material.dart';

extension Sized on num {
  SizedBox get height => SizedBox(
        height: toDouble(),
      );
  SizedBox get width => SizedBox(
        width: toDouble(),
      );
}

extension StringCasingExtension on String {
  String toFirstLetterCapital() {
    if (isEmpty) return this;
    return replaceAll(RegExp(r'[_-]'), ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }
}

