import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/shop_store.dart';
import '../widgets/cart_button.dart';
import '../widgets/campaign_strip.dart';
import '../widgets/drop_cover.dart';
import '../widgets/product_photo.dart';
import '../widgets/whatsapp_button.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.product});
  final Product product;

  Future<void> add(BuildContext context) async {
    try {
      await context.read<ShopStore>().changeQuantity(product, 1);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Себетке қосылды')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Себетті сақтай алмадық.')),
      );
    }
  }

  Widget buy(BuildContext context) => FilledButton.icon(
        onPressed: () => add(context),
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Себетке қосу'),
        style: FilledButton.styleFrom(
            minimumSize: const Size(180, 45),
            backgroundColor: campaignOrange,
            foregroundColor: Colors.black),
      );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 720;
      final info = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(product.title,
              style: TextStyle(
                  fontFamily: displayFace,
                  fontSize: wide ? 36 : 24,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          if (product.priceOnRequest)
            WhatsAppButton(
              label: 'Бағасын сұрау',
              message: priceQuestion(product.title),
            )
          else
            Text(product.displayPrice,
                style: Theme.of(context).textTheme.titleLarge),
          if (wide) ...[const SizedBox(height: 17), buy(context)],
          const SizedBox(height: 20),
          Text(product.description),
          if (product.priceOnRequest) ...[
            const SizedBox(height: 12),
            Text(product.kind == 'stickers'
                ? 'Бағасын WhatsApp арқылы біле аласың.'
                : 'Бағасы мен өлшемін WhatsApp арқылы біле аласың.'),
          ],
        ],
      );
      return Scaffold(
        appBar: AppBar(
            title: const Text('Тауар туралы'), actions: const [CartButton()]),
        bottomNavigationBar: wide
            ? null
            : SafeArea(
                minimum: const EdgeInsets.fromLTRB(18, 5, 18, 12),
                child: buy(context),
              ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: ListView(
              padding: EdgeInsets.all(wide ? 34 : 18),
              children: [
                if (wide)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 6, child: ProductPhoto(product: product)),
                    const SizedBox(width: 38),
                    Expanded(
                        flex: 4,
                        child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: info)),
                  ])
                else ...[
                  ProductPhoto(product: product),
                  const SizedBox(height: 18),
                  info
                ],
              ],
            ),
          ),
        ),
      );
    });
  }
}
