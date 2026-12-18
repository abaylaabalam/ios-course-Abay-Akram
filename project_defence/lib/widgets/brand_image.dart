import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class BrandImage extends StatelessWidget {
  const BrandImage(this.path,
      {super.key, this.width, this.height, this.fit = BoxFit.contain});
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return IgnorePointer(
        child: Image.network(
          Uri.base.resolve('assets/$path').toString(),
          width: width,
          height: height,
          fit: fit,
          webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        ),
      );
    }
    return Image.asset(path, width: width, height: height, fit: fit);
  }
}
