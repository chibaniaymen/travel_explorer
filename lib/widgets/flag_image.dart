import 'package:flutter/material.dart';

/// A flag loaded from the network, with a loader and a readable fallback.
class FlagImage extends StatelessWidget {
  const FlagImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.semanticLabel,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      key: ValueKey(url), // new URL = new image, never a recycled one
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      fit: fit,
      width: width,
      height: height,
      semanticLabel: semanticLabel,
      errorBuilder: (context, error, stack) => SizedBox(
        width: width,
        height: height,
        child: const Center(child: Icon(Icons.flag_outlined, size: 40)),
      ),
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : SizedBox(
              width: width,
              height: height,
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
    );
  }
}
