import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductPhoto extends StatelessWidget {
  const ProductPhoto({
    super.key,
    required this.product,
    this.hero = true,
    this.front = false,
  });
  final Product product;
  final bool hero;
  final bool front;

  @override
  Widget build(BuildContext context) {
    const fallback = Center(child: Icon(Icons.checkroom, size: 42));
    final mockup = front ? product.frontMockup : null;
    final localImage = mockup ?? product.imageAsset;
    final image = localImage == null
        ? Image.network(
            product.imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (_, error, stack) => fallback,
          )
        : Image.asset(localImage,
            fit: BoxFit.contain, errorBuilder: (_, error, stack) => fallback);
    final picture = ClipRRect(
      borderRadius: BorderRadius.zero,
      child: ColoredBox(
        color: mockup == null &&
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
