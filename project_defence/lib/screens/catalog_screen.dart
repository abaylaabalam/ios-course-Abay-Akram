import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/shop_store.dart';
import '../services/catalog_api.dart';
import '../widgets/cart_button.dart';
import '../widgets/product_tile.dart';
import 'detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.api});
  final CatalogApi api;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const categories = {
    'all': 'Барлығы',
    'shirt': 'Жейделер',
    'stickers': 'Жапсырмалар',
  };

  late Future<List<Product>> products;
  String category = 'all';
  String query = '';
  Timer? searchDelay;

  @override
  void initState() {
    super.initState();
    products = loadProducts();
  }

  @override
  void dispose() {
    searchDelay?.cancel();
    super.dispose();
  }

  Future<List<Product>> loadProducts() async {
    final loaded = await widget.api.fetchProducts();
    if (mounted) await context.read<ShopStore>().syncCartPrices(loaded);
    return loaded;
  }

  Future<void> reload() async {
    final request = loadProducts();
    setState(() {
      products = request;
    });
    try {
      await request;
    } catch (_) {
      // FutureBuilder shows the error, including when refreshing.
    }
  }

  void searchFor(String value) {
    searchDelay?.cancel();
    searchDelay = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => query = value.trim().toLowerCase());
    });
  }

  bool matches(Product item) {
    const aliases = {1086: 'jeltoqsan', 1011: 'janaozen', 1022: 'qantar'};
    final words = '${item.title} ${item.description} ${aliases[item.id] ?? ''}';
    return (category == 'all' || item.kind == category) &&
        words.toLowerCase().contains(query);
  }

  void openProduct(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => DetailScreen(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<ShopStore>().darkMode;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image(
              image: AssetImage('assets/brand/quma-logo-white.png'),
              width: 27,
              height: 27,
            ),
            SizedBox(width: 8),
            Flexible(
              child: Text('QUMAWEAR',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'MedeoDisplay',
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  )),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: dark ? 'Жарық тақырып' : 'Қараңғы тақырып',
            onPressed: () => context.read<ShopStore>().setDarkMode(!dark),
            icon: Icon(
                dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
          const CartButton(),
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
                    const Icon(Icons.wifi_off_outlined, size: 32),
                    const SizedBox(height: 12),
                    const Text('Тауарлар жүктелмеді. Интернетті тексер.',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                        onPressed: reload, child: const Text('Қайта көру')),
                  ],
                ),
              ),
            );
          }

          final loaded = snapshot.data ?? [];
          final items = loaded.where(matches).toList();
          Product? featured;
          if (category == 'all' && query.isEmpty) {
            for (final item in loaded) {
              if (item.id == 1086) {
                featured = item;
                break;
              }
            }
          }
          final posterProduct = featured;
          return LayoutBuilder(builder: (context, constraints) {
            final columns = constraints.maxWidth >= 960
                ? 4
                : constraints.maxWidth >= 600
                    ? 3
                    : 2;
            return RefreshIndicator(
              onRefresh: reload,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Дүкен',
                              style:
                                  Theme.of(context).textTheme.headlineMedium),
                          const SizedBox(height: 12),
                          TextField(
                            onChanged: searchFor,
                            decoration: const InputDecoration(
                              hintText: 'Тауар іздеу',
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final group in categories.entries)
                                ChoiceChip(
                                  showCheckmark: false,
                                  label: Text(group.value),
                                  selected: category == group.key,
                                  onSelected: (_) =>
                                      setState(() => category = group.key),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (posterProduct != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: InkWell(
                          onTap: () => openProduct(posterProduct),
                          child: Row(
                            children: [
                              Image.asset(
                                'assets/brand/campaign-86.jpg',
                                width: 112,
                                height: 76,
                                fit: BoxFit.cover,
                                excludeFromSemantics: true,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  posterProduct.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                child: Icon(Icons.chevron_right),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    sliver: items.isEmpty
                        ? const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Center(child: Text('Тауар табылмады.')),
                            ),
                          )
                        : SliverGrid.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              childAspectRatio: .78,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 12,
                            ),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final product = items[index];
                              return ProductTile(
                                product: product,
                                onOpen: () => openProduct(product),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          });
        },
      ),
    );
  }
}
