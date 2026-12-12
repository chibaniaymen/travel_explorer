import 'package:flutter/material.dart';

class FlagImage extends StatelessWidget {
  const FlagImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      key: ValueKey(url), // new URL = new image, never a recycled one
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (context, error, stack) =>
      const Center(child: Icon(Icons.flag_outlined, size: 40)),
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}