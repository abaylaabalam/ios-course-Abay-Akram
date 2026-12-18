import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
    return MaterialApp(
      title: 'Qumawear',
      locale: const Locale('kk'),
      supportedLocales: const [Locale('kk')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      theme: shopTheme(Brightness.light),
      darkTheme: shopTheme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: CatalogScreen(api: api),
    );
  }
}

ThemeData shopTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final neutral = ColorScheme.fromSeed(
    seedColor: const Color(0xFF303030),
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
  ).copyWith(
    surface: dark ? const Color(0xFF0A0A0A) : Colors.white,
    onSurface: dark ? Colors.white : const Color(0xFF141414),
    primary: dark ? Colors.white : const Color(0xFF141414),
    onPrimary: dark ? const Color(0xFF141414) : Colors.white,
    surfaceContainerLow:
        dark ? const Color(0xFF202020) : const Color(0xFFF4F4F4),
    surfaceContainer: dark ? const Color(0xFF222222) : const Color(0xFFF3F3F3),
    secondaryContainer:
        dark ? const Color(0xFF343434) : const Color(0xFFE8E8E8),
    onSecondaryContainer: dark ? Colors.white : Colors.black,
    outline: dark ? const Color(0xFF737373) : const Color(0xFF858585),
  );
  const corners = RoundedRectangleBorder();
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'MedeoSans',
    colorScheme: neutral,
    scaffoldBackgroundColor: neutral.surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF101010),
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: corners),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(shape: corners),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: corners),
    ),
  );
}
