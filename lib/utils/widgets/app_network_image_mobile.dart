import 'dart:ui';
import 'package:flutter/material.dart';

Widget buildNetworkImage({
  required String url,
  required BoxFit fit,
  double? width,
  double? height,
  required Widget Function(BuildContext, Object, StackTrace?) errorBuilder,
  bool useBlurPlaceholder = true,
}) {
  if (useBlurPlaceholder) {
    return _BlurMobileImage(
      url: url,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: errorBuilder,
    );
  }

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

class _BlurMobileImage extends StatefulWidget {
  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget Function(BuildContext, Object, StackTrace?) errorBuilder;

  const _BlurMobileImage({
    required this.url,
    required this.fit,
    this.width,
    this.height,
    required this.errorBuilder,
  });

  @override
  State<_BlurMobileImage> createState() => _BlurMobileImageState();
}

class _BlurMobileImageState extends State<_BlurMobileImage> {
  bool _isLoaded = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (!_isLoaded)
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: const Color(0xFFE5E7EB),
                child: Image.network(
                  widget.url,
                  fit: widget.fit,
                  width: widget.width,
                  height: widget.height,
                  errorBuilder: widget.errorBuilder,
                ),
              ),
            ),
          ),
        Image.network(
          widget.url,
          fit: widget.fit,
          width: widget.width,
          height: widget.height,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) {
              return child;
            }
            return AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 400),
              onEnd: () {
                if (frame != null) {
                  setState(() {
                    _isLoaded = true;
                  });
                }
              },
              child: child,
            );
          },
          errorBuilder: widget.errorBuilder,
        ),
      ],
    );
  }
}
