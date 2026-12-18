import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/shop_store.dart';
import '../widgets/cart_button.dart';
import '../widgets/product_photo.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text('О товаре'), actions: const [CartButton()]),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(18, 6, 18, 12),
        child: Center(
          heightFactor: 1,
          child: SizedBox(
            width: 624,
            child: FilledButton.icon(
              onPressed: () async {
                try {
                  await context.read<ShopStore>().changeQuantity(product, 1);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Добавлено в корзину')),
                  );
                } catch (_) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                            Text('Не удалось сохранить корзину на устройстве')),
                  );
                }
              },
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('В корзину'),
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 660),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              ProductPhoto(product: product),
              const SizedBox(height: 18),
              Text(product.title,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(priceLabel(product.price, currency: product.currency),
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              Text(product.description),
            ],
          ),
        ),
      ),
    );
  }
}
