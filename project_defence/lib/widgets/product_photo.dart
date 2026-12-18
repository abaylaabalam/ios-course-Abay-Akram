import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductPhoto extends StatelessWidget {
  const ProductPhoto({super.key, required this.product, this.hero = true});
  final Product product;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    const fallback = Center(child: Icon(Icons.checkroom, size: 42));
    final localImage = product.imageAsset;
    final image = localImage == null
        ? Image.network(
            product.imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (_, error, stack) => fallback,
          )
        : Image.asset(
            localImage,
            fit: BoxFit.contain,
            errorBuilder: (_, error, stack) => fallback,
          );
    final picture = ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: AspectRatio(
          aspectRatio: 1.15,
          child: Padding(padding: const EdgeInsets.all(10), child: image),
        ),
      ),
    );
    if (!hero) return picture;
    return Hero(tag: 'product-${product.id}', child: picture);
  }
}
