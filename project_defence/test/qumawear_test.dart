import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:qumawear/main.dart';
import 'package:qumawear/widgets/whatsapp_button.dart';
import 'package:qumawear/widgets/product_photo.dart';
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
  TestWidgetsFlutterBinding.ensureInitialized();

  test('All twenty sale listings have bundled images', () async {
    final api = CatalogApi(MockClient((_) async => http.Response('', 500)));
    final catalog = await api.fetchProducts();
    expect(catalog.length, 20);
    expect(catalog.where((item) => item.kind == 'shirt').length, 19);
    expect(catalog.where((item) => item.kind == 'stickers').length, 1);
    expect(catalog.every((item) => item.priceOnRequest), isTrue);
    for (final item in catalog) {
      expect((await rootBundle.load(item.imageAsset!)).lengthInBytes,
          greaterThan(0));
    }
  });

  test('Checkout uses the brand number and keeps the cart message', () {
    const message = 'Желтоқсан 86 × 2';
    final link = qumaWhatsApp(text: message);
    expect(link.host, 'wa.me');
    expect(link.path, '/77076235733');
    expect(link.queryParameters['text'], message);
  });

  test('Integer JSON prices become doubles', () {
    expect(Product.fromJson(productJson).price, isA<double>());
    expect(priceLabel(12990, currency: 'KZT'), '12 990 ₸');
  });

  test('Reload restores theme, quantities and total', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = ShopStore(prefs);
    await first.changeQuantity(Product.fromJson(productJson), 2);
    await first.setDarkMode(false);
    final restarted = ShopStore(prefs);
    expect(restarted.count, 2);
    expect(restarted.total, 38.0);
    expect(restarted.darkMode, isFalse);
  });

  for (final width in [320.0, 390.0, 430.0, 1024.0]) {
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
      expect(find.text('Қайта көру'), findsOneWidget);
      await tester.tap(find.text('Қайта көру'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Топтаманы көру'));
      await tester.pumpAndSettle();
      final details = find.text('Сатып алу');
      if (details.evaluate().isEmpty ||
          !details.hitTestable().evaluate().isNotEmpty) {
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -275));
        await tester.pumpAndSettle();
      }
      expect(find.text('City Shirt'), findsOneWidget);
      await tester.ensureVisible(details);
      await tester.pumpAndSettle();
      final photo = find.byType(ProductPhoto).first;
      await tester.ensureVisible(photo);
      await tester.pumpAndSettle();
      await tester.tap(photo);
      await tester.pumpAndSettle();
      expect(find.text('Тауар туралы'), findsOneWidget);
      final button = find.text('Себетке қосу');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Себет'));
      await tester.pumpAndSettle();
      expect(find.text('Себет (1)'), findsOneWidget);
      await tester.tap(find.byTooltip('Біреуін қосу'));
      await tester.pumpAndSettle();
      expect(find.text('Себет (2)'), findsOneWidget);
      expect(find.text('WhatsApp арқылы тапсырыс беру'), findsOneWidget);
      expect(find.textContaining('City Shirt × 2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
