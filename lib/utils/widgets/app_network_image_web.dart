// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';

final Set<String> _registeredFactories = {};

Widget buildNetworkImage({
  required String url,
  required BoxFit fit,
  double? width,
  double? height,
  required Widget Function(BuildContext, Object, StackTrace?) errorBuilder,
}) {
  final String viewType = 'app_network_image_${url.hashCode}_${fit.toString().hashCode}';

  if (!_registeredFactories.contains(viewType)) {
    _registeredFactories.add(viewType);
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final img = html.ImageElement()
        ..src = url
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = _fitToCss(fit)
        ..style.borderRadius = 'inherit'
        ..style.pointerEvents = 'none';
      return img;
    });
  }

  return SizedBox(
    width: width ?? double.infinity,
    height: height ?? 140,
    child: HtmlElementView(
      viewType: viewType,
    ),
  );
}

String _fitToCss(BoxFit fit) {
  switch (fit) {
    case BoxFit.cover:
      return 'cover';
    case BoxFit.contain:
      return 'contain';
    case BoxFit.fill:
      return 'fill';
    case BoxFit.fitWidth:
    case BoxFit.fitHeight:
    case BoxFit.none:
    case BoxFit.scaleDown:
      return 'cover';
  }
}
