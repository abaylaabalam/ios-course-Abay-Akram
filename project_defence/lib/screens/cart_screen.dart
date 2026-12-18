import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../widgets/whatsapp_button.dart';
import 'package:flutter/services.dart';
import '../providers/shop_store.dart';
import '../widgets/product_photo.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ShopStore>();
    return Scaffold(
      appBar: AppBar(title: Text('Себет (${store.count})')),
      body: store.cart.isEmpty
          ? const Center(child: Text('Себетің әзірге бос'))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 660),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final item in store.cart)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  SizedBox(
                                      width: 64,
                                      child: ProductPhoto(
                                          product: item.product, hero: false)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(item.product.title,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  IconButton(
                                    tooltip: 'Біреуін азайту',
                                    onPressed: () =>
                                        update(context, item.product, -1),
                                    icon: const Icon(Icons.remove),
                                  ),
                                  Text('${item.quantity}'),
                                  IconButton(
                                    tooltip: 'Біреуін қосу',
                                    onPressed: () =>
                                        update(context, item.product, 1),
                                    icon: const Icon(Icons.add),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(item.product.priceOnRequest
                                      ? item.product.displayPrice
                                      : priceLabel(item.total,
                                          currency: item.product.currency)),
                                ],
                              )
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    if (store.cart.any((item) => item.product.priceOnRequest))
                      const Text('Тапсырыс сомасын WhatsApp-та нақтылаймыз.')
                    else
                      Text(
                        'Барлығы: ${priceLabel(store.total, currency: store.cart.first.product.currency)}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () async {
                        final lines = store.cart
                            .map((i) => '${i.product.title} × ${i.quantity}');
                        await Clipboard.setData(ClipboardData(
                          text: [
                            'Сәлем! Мына үлгілерге тапсырыс бергім келеді:',
                            ...lines
                          ].join('\n'),
                        ));
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Тапсырыс тізімі көшірілді.')),
                        );
                      },
                      child: const Text('Тапсырыс тізімін көшіру'),
                    ),
                    const SizedBox(height: 8),
                    const WhatsAppButton(filled: true),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> update(BuildContext context, Product product, int amount) async {
    try {
      await context.read<ShopStore>().changeQuantity(product, amount);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Себетті сақтай алмадық.')),
      );
    }
  }
}
