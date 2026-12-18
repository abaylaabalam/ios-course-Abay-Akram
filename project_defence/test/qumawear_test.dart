import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:qumawear/main.dart';
import 'package:qumawear/models/product.dart';
import 'package:qumawear/providers/shop_store.dart';
import 'package:qumawear/services/catalog_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

const productJson = {
  'id': 1,
  'title': 'City Shirt',
  'description': 'Sample shirt',
  'price': 19,
  'thumbnail': 'https://example.invalid/shirt.png',
};

String body() => jsonEncode({
      'products': [productJson]
    });

void main() {
  test('Integer JSON prices become doubles', () {
    expect(Product.fromJson(productJson).price, isA<double>());
    expect(priceLabel(12990, currency: 'KZT'), '12 990 ₸');
  });

  test('Reload restores theme, quantities and total', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = ShopStore(prefs);
    await first.changeQuantity(Product.fromJson(productJson), 2);
    await first.setDarkMode(true);
    final restarted = ShopStore(prefs);
    expect(restarted.count, 2);
    expect(restarted.total, 38.0);
    expect(restarted.darkMode, isTrue);
  });

  for (final width in [320.0, 1024.0]) {
    testWidgets('Catalog, retry and cart at width $width', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var requests = 0;
      final api = CatalogApi(MockClient((_) async {
        requests++;
        return requests == 1
            ? http.Response('', 503)
            : http.Response(body(), 200);
      }), demo: true);
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ShopStore(prefs),
          child: QumaApp(api: api),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Повторить'), findsOneWidget);
      await tester.tap(find.text('Повторить'));
      await tester.pumpAndSettle();
      expect(find.text('City Shirt'), findsOneWidget);
      final details = find.text('Открыть ↗');
      if (width > 600) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -330));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(details);
      await tester.pumpAndSettle();
      await tester.tap(details);
      await tester.pumpAndSettle();
      final button = find.text('В корзину');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Корзина'));
      await tester.pumpAndSettle();
      expect(find.text('Корзина (1)'), findsOneWidget);
      await tester.tap(find.byTooltip('Добавить одну единицу'));
      await tester.pumpAndSettle();
      expect(find.text('Корзина (2)'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
