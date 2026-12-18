import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class CatalogApi {
  const CatalogApi(this.client);

  final http.Client client;

  Future<List<Product>> fetchProducts() async {
    final url = Uri.https('dummyjson.com', '/products/category/mens-shirts');
    final response = await client.get(url).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw Exception('Catalog status: ${response.statusCode}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final products = body['products'] as List<dynamic>;
    return products
        .map((entry) => Product.fromJson(entry as Map<String, dynamic>))
        .toList();
  }
}
