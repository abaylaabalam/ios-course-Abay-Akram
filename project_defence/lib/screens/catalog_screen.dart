import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/shop_store.dart';
import '../services/catalog_api.dart';
import '../widgets/cart_button.dart';
import '../widgets/product_photo.dart';
import 'detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.api});
  final CatalogApi api;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<Product>> products;

  @override
  void initState() {
    super.initState();
    products = widget.api.fetchProducts();
  }

  Future<void> reload() async {
    final request = widget.api.fetchProducts();
    setState(() {
      products = request;
    });
    try {
      await request;
    } catch (_) {
      // FutureBuilder displays the error and lets the user try again.
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<ShopStore>().darkMode;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('QUMAWEAR',
            style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.7)),
        actions: [
          IconButton(
            tooltip: dark ? 'Светлая тема' : 'Тёмная тема',
            onPressed: () => context.read<ShopStore>().setDarkMode(!dark),
            icon: Icon(
                dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
          const CartButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: products,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 34),
                    const SizedBox(height: 12),
                    const Text('Не удалось загрузить каталог.',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                        onPressed: reload, child: const Text('Повторить')),
                  ],
                ),
              ),
            );
          }
          final items = snapshot.data ?? [];
          return RefreshIndicator(
            onRefresh: reload,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  sliver: SliverToBoxAdapter(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('DROP 01  /  DAILY WEAR',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                    color: colors.onPrimaryContainer)),
                            const SizedBox(height: 10),
                            Text('Городской стиль\nна каждый день',
                                style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 30,
                                    height: 1.02,
                                    color: colors.onPrimaryContainer)),
                            const SizedBox(height: 11),
                            Text('Учебный каталог · цены в USD',
                                style: TextStyle(
                                    color: colors.onPrimaryContainer)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  sliver: items.isEmpty
                      ? const SliverToBoxAdapter(child: Text('Нет товаров'))
                      : SliverGrid.builder(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 330,
                            mainAxisExtent: 255,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 12,
                          ),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return Material(
                              color: colors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(18),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                      builder: (_) =>
                                          DetailScreen(product: item)),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                          child: ProductPhoto(product: item)),
                                      const SizedBox(height: 9),
                                      Text(item.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                      const SizedBox(height: 4),
                                      Text(priceLabel(item.price),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                              color: colors.primary,
                                              fontWeight: FontWeight.w800)),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
