import 'package:flutter/material.dart';
import '../models/product.dart';
import 'product_photo.dart';

class ProductGallery extends StatefulWidget {
  const ProductGallery({super.key, required this.product});
  final Product product;

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  final pages = PageController();
  int current = 0;

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    if (product.alternateMockup == null) return ProductPhoto(product: product);

    final labels = product.originalIsBack
        ? const ['Артқы бет · түпнұсқа', 'Алдыңғы бет · макет']
        : const ['Алдыңғы бет · түпнұсқа', 'Артқы бет · макет'];
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.15,
          child: PageView(
            controller: pages,
            onPageChanged: (index) => setState(() => current = index),
            children: [
              ProductPhoto(product: product),
              ProductPhoto(product: product, alternate: true, hero: false),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: List.generate(labels.length, (index) {
            return ChoiceChip(
              showCheckmark: false,
              label: Text(labels[index]),
              selected: current == index,
              onSelected: (_) => pages.animateToPage(index,
                  duration: const Duration(milliseconds: 230),
                  curve: Curves.easeOut),
            );
          }),
        ),
      ],
    );
  }
}
