import 'package:flutter/material.dart';
import '../models/product.dart';
import 'product_photo.dart';

class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product, required this.onOpen});
  final Product product;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SizedBox(
              width: double.infinity,
              child: ProductPhoto(product: product, front: true),
            ),
          ),
          const SizedBox(height: 8),
          Text(product.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          if (product.frontMockup != null)
            const Text('Алдыңғы бет · макет',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11)),
          Text(
              product.priceOnRequest
                  ? 'Бағасы сұрау бойынша'
                  : product.displayPrice,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              )),
        ],
      ),
    );
  }
}
