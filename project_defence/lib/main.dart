import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/shop_store.dart';
import 'screens/catalog_screen.dart';
import 'services/catalog_api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ChangeNotifierProvider(
      create: (_) => ShopStore(prefs),
      child: QumaApp(api: CatalogApi(http.Client())),
    ),
  );
}

class QumaApp extends StatelessWidget {
  const QumaApp({super.key, required this.api});
  final CatalogApi api;

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<ShopStore>().darkMode;
    const seed = Color(0xFF945232);
    return MaterialApp(
      title: 'Qumawear',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8F4ED),
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF171614),
        colorScheme:
            ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: CatalogScreen(api: api),
    );
  }
}
