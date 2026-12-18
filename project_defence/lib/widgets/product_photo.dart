import 'package:flutter/material.dart';
import '../models/product.dart';
import 'brand_image.dart';

class ProductPhoto extends StatelessWidget {
  const ProductPhoto({
    super.key,
    required this.product,
    this.hero = true,
    this.alternate = false,
  });
  final Product product;
  final bool hero;
  final bool alternate;

  @override
  Widget build(BuildContext context) {
    const fallback = Center(child: Icon(Icons.checkroom, size: 42));
    final mockup = alternate ? product.alternateMockup : null;
    final localImage = mockup ?? product.imageAsset;
    final image = localImage == null
        ? Image.network(
            product.imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (_, error, stack) => fallback,
          )
        : BrandImage(localImage);
    final picture = ClipRRect(
      borderRadius: BorderRadius.zero,
      child: ColoredBox(
        color: mockup == 'assets/brand/back-white.webp' ||
                mockup == null &&
                    const {1103, 1105, 1107, 1109, 1110, 1111, 1112, 1119}
                        .contains(product.id)
            ? Colors.black
            : Colors.white,
        child: AspectRatio(
          aspectRatio: 1.15,
          child: image,
        ),
      ),
    );
    if (!hero) return picture;
    return Hero(tag: 'product-${product.id}', child: picture);
  }
}
