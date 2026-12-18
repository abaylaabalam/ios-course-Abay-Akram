# Qumawear

A Flutter store for the Mobile Development (RMPFlutter 3301) project defense. It has a Kazakh interface, an HTTPS catalog, product galleries, a shared cart, and WhatsApp order handoff. It does not charge or send orders automatically.

## Screenshots

Captured from Flutter at 390 × 844 logical pixels.

<table>
<tr><th>Catalog</th><th>Product</th><th>Cart</th></tr>
<tr>
<td><img src="docs/screenshots/catalog.png" width="210" alt="Qumawear catalog"></td>
<td><img src="docs/screenshots/product.png" width="210" alt="Product and its two angles"></td>
<td><img src="docs/screenshots/cart.png" width="210" alt="Cart with quantity, total and WhatsApp button"></td>
</tr>
</table>

The original print photo appears first. The second angle, when reconstructed, is labeled as a mockup. T-shirts cost 14,990 KZT, and the stickers cost 1,500 KZT. The cart copy icon copies order text only. The WhatsApp button opens a pre-filled chat directly. If the browser blocks the chat, copy the order text using the cart icon.

## Run locally

```sh
flutter pub get
flutter devices
flutter run -d DEVICE_ID
flutter analyze
flutter test
```

The default phone build fetches the catalog over HTTPS from the public `project-defence` branch. The browser uses same-origin `catalog.json`. Override with `--dart-define=QUMA_CATALOG_URL=https://...` only if needed. For a local UI check without the server, use `--dart-define=QUMA_OFFLINE=true`. To run the native iPhone build, use a compatible Xcode platform and sign for the device; one iOS or Android device/emulator is sufficient for the defense.

## Dependencies

| Package | Purpose |
|---|---|
| Flutter, `flutter_localizations` | Screens, navigation, Kazakh interface |
| `provider` | Shares one `ShopStore` across the screens |
| `http` | Loads the catalog with HTTPS GET |
| `shared_preferences` | Saves the theme and JSON cart |
| `url_launcher` | Opens WhatsApp |
| `web` | Displays same-origin photos in the web preview |
| `flutter_test`, `flutter_lints` | Tests and Dart lint rules |

## Code and defense

- `main.dart`: awaits preferences before `runApp()`. The theme is restored in the store.
- `services/catalog_api.dart`: asynchronous HTTP request and JSON parsing. The catalog screen shows loading, success or retry.
- `models/product.dart`: reads JSON price as `num` before converting it to `double`.
- `providers/shop_store.dart`: updates quantities, notifies listeners, and stores JSON to disk.
- `screens/` and `widgets/`: catalog, product and cart. `Navigator` connects them, `PageView` switches angles, and a `Hero` connects the original image across screens.

**3–4 minute live demo:** open the catalog, show a product and change its quantity in the cart. Switch the theme, fully close the app and reopen to show the theme and cart persist. Turn off the network and refresh; reconnect and tap «Қайта көру». In the 2–3 minute code Q&A, point to `context.watch` for reactive UI and `context.read` for a button action. The in-browser preview is not a substitute for the native device or simulator test.
