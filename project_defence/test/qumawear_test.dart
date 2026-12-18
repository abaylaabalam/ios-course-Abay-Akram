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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('All twenty sale listings have bundled images', () async {
    final api = CatalogApi(MockClient((_) async => http.Response('', 500)));
    final catalog = await api.fetchProducts();
    expect(catalog.length, 20);
    expect(catalog.where((item) => item.kind == 'shirt').length, 19);
    expect(catalog.where((item) => item.kind == 'stickers').length, 1);
    expect(
        catalog.every((item) => !item.priceOnRequest && item.currency == 'KZT'),
        isTrue);
    expect(
        catalog
            .where((item) => item.kind == 'shirt')
            .map((item) => item.price)
            .toSet(),
        {14990.0});
    expect(catalog.singleWhere((item) => item.kind == 'stickers').price, 1500);
    final fronts = catalog.where((item) => item.frontMockup != null).toList();
    expect(fronts.length, 4);
    for (final item in fronts) {
      expect((await rootBundle.load(item.frontMockup!)).lengthInBytes,
          greaterThan(0));
    }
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

  test('A saved cart gets new prices without losing quantity', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ShopStore(prefs);
    final old =
        Product.fromJson({...productJson, 'price': 0, 'priceOnRequest': true});
    final latest =
        Product.fromJson({...productJson, 'price': 14990, 'currency': 'KZT'});
    await store.changeQuantity(old, 2);
    await store.syncCartPrices([latest]);
    expect(store.count, 2);
    expect(store.total, 29980);
    expect(ShopStore(prefs).total, 29980);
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
            : http.Response(
                jsonEncode({
                  'products': [
                    productJson,
                    {...productJson, 'id': 1086, 'title': 'Желтоқсан 86'}
                  ]
                }),
                200,
                headers: {'content-type': 'application/json; charset=utf-8'});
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
      expect(find.text('Топтаманы көру'), findsNothing);
      expect(find.byIcon(Icons.menu), findsNothing);
      expect(find.text('City Shirt'), findsOneWidget);
      final poster = find.byWidgetPredicate((widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/brand/campaign-86.jpg');
      expect(poster, findsOneWidget);
      await tester.tap(poster);
      await tester.pumpAndSettle();
      expect(find.text('Тауар туралы'), findsOneWidget);
      await tester.tap(find.text('Артқы бет · түпнұсқа'));
      await tester.pumpAndSettle();
      final back = tester.widget<ChoiceChip>(
          find.widgetWithText(ChoiceChip, 'Артқы бет · түпнұсқа'));
      expect(back.selected, isTrue);
      Navigator.of(tester.element(find.text('Тауар туралы'))).pop();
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
      expect(find.byTooltip('Тапсырыс тізімін көшіру'), findsOneWidget);
      final checkout = tester.widget<WhatsAppButton>(
          find.widgetWithText(WhatsAppButton, 'WhatsApp арқылы тапсырыс беру'));
      expect(checkout.message, contains('City Shirt × 2'));
      expect(tester.takeException(), isNull);
    });
  }
}
