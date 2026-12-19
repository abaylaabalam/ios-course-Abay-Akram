import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class CatalogApi {
  const CatalogApi(this.client, {this.endpoint, this.bundled = false});
  final http.Client client;
  final Uri? endpoint;
  final bool bundled;

  static const catalogUrl = String.fromEnvironment('QUMA_CATALOG_URL');
  static const offline = bool.fromEnvironment('QUMA_OFFLINE');
  static const defaultCatalogUrl =
      'https://qumawear-catalog.sabaq-claude.workers.dev/products';

  Future<List<Product>> fetchProducts() async {
    if (bundled || offline) {
      return parse(await rootBundle.loadString('assets/brand/catalog.json'));
    }
    final url = endpoint ??
        Uri.parse(catalogUrl.isNotEmpty ? catalogUrl : defaultCatalogUrl);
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
