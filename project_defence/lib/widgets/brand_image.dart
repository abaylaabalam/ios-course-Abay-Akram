import 'package:flutter/material.dart';
import 'brand_image_native.dart'
    if (dart.library.js_interop) 'brand_image_web.dart' as platform;

class BrandImage extends StatelessWidget {
  const BrandImage(this.path,
      {super.key, this.width, this.height, this.fit = BoxFit.contain});
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) =>
      platform.brandAsset(path, width, height, fit);
}
