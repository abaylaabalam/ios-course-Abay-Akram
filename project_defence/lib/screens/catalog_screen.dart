import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/shop_store.dart';
import '../services/catalog_api.dart';
import '../widgets/cart_button.dart';
import '../widgets/lookbook_entry.dart';
import '../widgets/drop_cover.dart';
import 'detail_screen.dart';
import 'archive_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.api});
  final CatalogApi api;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<Product>> products;
  final catalogKey = GlobalKey();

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
        title: const BrandMark(),
        actions: [
          IconButton(
            tooltip: dark ? 'Светлая тема' : 'Тёмная тема',
            onPressed: () => context.read<ShopStore>().setDarkMode(!dark),
            icon: Icon(
                dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
          IconButton(
            tooltip: 'Архив',
            icon: const Icon(Icons.photo_library_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ArchiveScreen()),
            ),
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
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: DropCover(openCatalog: () {
                      final target = catalogKey.currentContext;
                      if (target != null) {
                        Scrollable.ensureVisible(target,
                            duration: const Duration(milliseconds: 280));
                      }
                    }),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      key: catalogKey,
                      children: [
                        const Expanded(
                          child: Text('Коллекция',
                              style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: displayFace)),
                        ),
                        Text(items.length.toString().padLeft(2, '0'),
                            style: TextStyle(
                                color: colors.primary,
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  sliver: items.isEmpty
                      ? const SliverToBoxAdapter(child: Text('Нет товаров'))
                      : SliverList.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return Center(
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 1020),
                                child: LookbookEntry(
                                  item: item,
                                  index: index,
                                  onOpen: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                        builder: (_) =>
                                            DetailScreen(product: item)),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(),
                        SizedBox(height: 7),
                        Text('Әр санның артында бір оқиға бар.',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 17)),
                        SizedBox(height: 5),
                        Text('JELTOQSAN   /   JANAOZEN   /   QANTAR',
                            style: TextStyle(fontSize: 10, letterSpacing: .7)),
                        SizedBox(height: 12),
                        Text('QUMAWEAR   /   86 · 11 · 22',
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.3)),
                      ],
                    ),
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
