import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/campaign_strip.dart';
import '../models/product.dart';
import '../providers/shop_store.dart';
import '../services/catalog_api.dart';
import '../widgets/cart_button.dart';
import '../widgets/lookbook_entry.dart';
import '../widgets/drop_cover.dart';
import 'detail_screen.dart';
import '../widgets/whatsapp_button.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.api});
  final CatalogApi api;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<Product>> products;
  final catalogKey = GlobalKey();
  final infoKey = GlobalKey();
  double catalogOffset = 0;
  final scroll = ScrollController();
  final searchController = TextEditingController();
  Timer? searchDelay;
  String query = '';

  @override
  void dispose() {
    searchDelay?.cancel();
    searchController.dispose();
    scroll.dispose();
    super.dispose();
  }

  void goTo(GlobalKey key) {
    final target = key.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(target,
          alignment: .14, duration: const Duration(milliseconds: 320));
    } else if (scroll.hasClients) {
      final offset = key == infoKey
          ? scroll.position.maxScrollExtent
          : (catalogOffset - 85).clamp(0.0, scroll.position.maxScrollExtent);
      scroll.animateTo(offset.toDouble(),
          duration: const Duration(milliseconds: 320), curve: Curves.easeOut);
    }
  }

  void openItem(Product item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => DetailScreen(product: item)),
    );
  }

  Future<void> openInstagram() async {
    try {
      if (await launchUrl(Uri.https('www.instagram.com', '/qumawear/'),
          mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {
      // The profile handle remains available to copy.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Instagram: @qumawear')),
    );
  }

  void searchFor(String value) {
    searchDelay?.cancel();
    searchDelay = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => query = value);
    });
  }

  bool matches(Product item, String search) {
    const prints = {1086: 'jeltoqsan', 1011: 'janaozen', 1022: 'qantar'};
    return search.isEmpty ||
        '${item.title} ${item.description} ${prints[item.id] ?? ''}'
            .toLowerCase()
            .contains(search);
  }

  String filter = 'all';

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
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final wide = width >= 720;
      final coverHeight = wide
          ? constraints.maxHeight
          : (width * 1.24 + 86)
              .clamp(360.0, constraints.maxHeight.clamp(360.0, 1000.0))
              .toDouble();
      final leadWidth = (width - (wide ? 76 + 54 : 32 + 10)) / (wide ? 4 : 2);
      final stripHeight = (leadWidth / .76) * (wide ? 1 : 2) + (wide ? 94 : 58);
      catalogOffset = coverHeight + stripHeight;
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: const Color(0xDF0A0A0A),
          title: const BrandMark(),
          flexibleSpace: wide
              ? SafeArea(
                  child: Center(
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      TextButton(
                          onPressed: () => goTo(catalogKey),
                          style: TextButton.styleFrom(
                              foregroundColor: Colors.white),
                          child: const Text('Дүкен')),
                      TextButton(
                          onPressed: () => goTo(infoKey),
                          style: TextButton.styleFrom(
                              foregroundColor: Colors.white),
                          child: const Text('Сатып алушыға')),
                      TextButton(
                          onPressed: () => goTo(infoKey),
                          style: TextButton.styleFrom(
                              foregroundColor: Colors.white),
                          child: const Text('Байланыс')),
                    ]),
                  ),
                )
              : null,
          actions: [
            if (!wide)
              PopupMenuButton<int>(
                tooltip: 'Мәзір',
                onSelected: (value) {
                  switch (value) {
                    case 0:
                      goTo(catalogKey);
                    case 1:
                      goTo(infoKey);
                    case 2:
                      openInstagram();
                    case 3:
                      context.read<ShopStore>().setDarkMode(!dark);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 0, child: Text('Дүкен')),
                  const PopupMenuItem(value: 1, child: Text('Сатып алушыға')),
                  const PopupMenuItem(value: 2, child: Text('Instagram')),
                  PopupMenuItem(
                      value: 3,
                      child: Text(dark ? 'Жарық көрініс' : 'Қараңғы көрініс')),
                ],
                icon: const Icon(Icons.menu),
              ),
            if (wide)
              const Padding(
                padding: EdgeInsets.only(right: 6),
                child: Center(child: WhatsAppButton(filled: true)),
              ),
            if (wide)
              IconButton(
                tooltip:
                    dark ? 'Жарық көрініске ауысу' : 'Қараңғы көрініске ауысу',
                onPressed: () => context.read<ShopStore>().setDarkMode(!dark),
                icon: Icon(dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined),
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
                      const Text('Топтаманы аша алмадық. Қайта көрейік пе?',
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
            final search = query.trim().toLowerCase();
            final items = loaded
                .where((item) =>
                    (filter == 'all' || item.kind == filter) &&
                    matches(item, search))
                .toList();
            return RefreshIndicator(
              onRefresh: reload,
              child: CustomScrollView(
                controller: scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.zero,
                    sliver: SliverToBoxAdapter(
                      child: DropCover(
                          height: coverHeight,
                          openCatalog: () => goTo(catalogKey)),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: CampaignStrip(
                        wide: wide,
                        onOpen: (id) {
                          for (final item in loaded) {
                            if (item.id == id) {
                              openItem(item);
                              break;
                            }
                          }
                        }),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                        wide ? 38 : 16, 18, wide ? 38 : 16, 12),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        key: catalogKey,
                        children: [
                          const Expanded(
                            child: Text('Дүкен',
                                style: TextStyle(
                                    fontSize: 34,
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
                    padding: EdgeInsets.fromLTRB(
                        wide ? 38 : 16, 0, wide ? 38 : 16, 16),
                    sliver: SliverToBoxAdapter(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final group in const {
                            'all': 'Барлығы',
                            'shirt': 'Жейделер',
                            'stickers': 'Жапсырмалар',
                          }.entries)
                            ChoiceChip(
                              label: Text(group.value),
                              selected: filter == group.key,
                              onSelected: (_) => setState(() {
                                filter = group.key;
                              }),
                            ),
                          SizedBox(
                            width: wide ? 250 : 188,
                            child: TextField(
                              controller: searchController,
                              onChanged: searchFor,
                              decoration: const InputDecoration(
                                hintText: 'Үлгіні іздеу',
                                isDense: true,
                                prefixIcon: Icon(Icons.search),
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                        wide ? 38 : 16, 4, wide ? 38 : 16, 34),
                    sliver: items.isEmpty
                        ? const SliverToBoxAdapter(
                            child: Text('Ештеңе табылмады.'))
                        : SliverGrid.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: wide ? 4 : 2,
                              mainAxisExtent: wide ? 364 : 260,
                              mainAxisSpacing: 22,
                              crossAxisSpacing: 12,
                            ),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return LookbookEntry(
                                item: item,
                                onOpen: () => openItem(item),
                              );
                            },
                          ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                        wide ? 38 : 16, 0, wide ? 38 : 16, 24),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        key: infoKey,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(),
                          const SizedBox(height: 20),
                          const Text('Қалай тапсырыс беруге болады?',
                              style: TextStyle(
                                  fontFamily: displayFace,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 26)),
                          const SizedBox(height: 10),
                          const Text(
                              'Ұнаған үлгіні себетке сал. Бағасы мен өлшемін WhatsApp-та нақтылаймыз.'),
                          const SizedBox(height: 20),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              const WhatsAppButton(),
                              OutlinedButton(
                                onPressed: openInstagram,
                                child: const Text('Instagram · @qumawear'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          const Text('QUMAWEAR',
                              style: TextStyle(
                                  fontFamily: displayFace,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900)),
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
    });
  }
}
