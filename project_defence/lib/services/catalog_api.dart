import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class CatalogApi {
  const CatalogApi(this.client, {this.demo = false});
  final http.Client client;
  final bool demo;

  static const catalogUrl = String.fromEnvironment('QUMA_CATALOG_URL');

  Future<List<Product>> fetchProducts() async {
    if (!kIsWeb && !demo && catalogUrl.isEmpty) {
      // The bundled collection stays usable on the simulator before hosting.
      return parse(await rootBundle.loadString('assets/brand/catalog.json'));
    }
    final url = demo
        ? Uri.https('dummyjson.com', '/products/category/mens-shirts')
        : catalogUrl.isNotEmpty
            ? Uri.parse(catalogUrl)
            : Uri.base.resolve('catalog.json');
    final response = await client.get(url).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw Exception('Catalog status: ${response.statusCode}');
    }
    return parse(utf8.decode(response.bodyBytes));
  }

  List<Product> parse(String payload) {
    final body = jsonDecode(payload) as Map<String, dynamic>;
    final products = body['products'] as List<dynamic>;
    return products
        .map((entry) => Product.fromJson(entry as Map<String, dynamic>))
        .toList();
  }
}
