import 'package:flutter/material.dart';
import 'app_network_image_mobile.dart' if (dart.library.html) 'app_network_image_web.dart' as impl;

class AppNetworkImage extends StatelessWidget {
  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget Function(BuildContext, Object, StackTrace?)? errorBuilder;
  final bool useBlurPlaceholder;

  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.errorBuilder,
    this.useBlurPlaceholder = true,
  });

  @override
  Widget build(BuildContext context) {
    String cleanUrl = url.trim();
    if (cleanUrl.isEmpty || cleanUrl == 'null') {
      return _defaultError(context);
    }
    if (!cleanUrl.startsWith('http') && !cleanUrl.startsWith('assets/') && !cleanUrl.startsWith('blob:')) {
      cleanUrl = "https://gaongotha-storage.s3.ap-south-1.amazonaws.com/$cleanUrl";
    }

    return impl.buildNetworkImage(
      url: cleanUrl,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: errorBuilder ?? (context, error, stack) => _defaultError(context),
      useBlurPlaceholder: useBlurPlaceholder,
    );
  }

  Widget _defaultError(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height ?? 140,
      color: const Color(0xFFE5E7EB),
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: Color(0xFF9CA3AF),
          size: 32,
        ),
      ),
    );
  }
}
