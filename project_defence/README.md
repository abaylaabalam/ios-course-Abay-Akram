# Qumawear

Flutter storefront for a university defense. The brand collection uses Qumawear’s own public Instagram photos. The web app reads a JSON endpoint; the iOS app can use the same cloud endpoint with `--dart-define=QUMA_CATALOG_URL=https://.../catalog.json`. Without that flag, iOS reads a bundled snapshot. T-shirts cost 14,990 KZT and the sticker pack costs 1,500 KZT. WhatsApp is used to confirm the order and available sizes. Four featured listings have a labeled front mockup generated from the collection’s reference photos; the original print photo is the second image. The app does not charge or send orders automatically.

## Run on the Mac

Open this folder in Antigravity or VS Code. Install Flutter and Xcode if needed. In the terminal:

```sh
flutter pub get
open -a Simulator
flutter devices
flutter run -d <simulator-id>
```

Replace `<simulator-id>` with the iPhone device ID from the output. For the live REST requirement on iOS, add the cloud catalog flag shown above. For a browser preview, use `flutter run -d chrome`.

```sh
flutter analyze
flutter test
flutter build web --release
```

Upload the contents of `build/web` to a static hosting service if you want a demo URL. The exam requires a public GitHub repo. Verify the repo and demo URL before submitting; use the repository URL if that is what the Canvas submission expects, or include the repository link in the hosted demo's README/about material.

## Where to look

- `lib/main.dart`: reads preferences before the first screen and provides the store.
- `lib/services/catalog_api.dart`: receives real JSON over HTTP.
- `lib/models/product.dart`: parses price as `num`, then calls `.toDouble()`.
- `lib/providers/shop_store.dart`: one cart for all screens; calls `notifyListeners()` and saves locally.
- `lib/screens/`: catalog, product detail and cart.
- `lib/widgets/`: reused photos, Hero and cart badge.

## Three-minute demo

1. **0:00–0:45:** Open the catalog. In the browser or when using the cloud catalog flag, explain that the products come from the HTTP JSON endpoint. Tap a product and show the Hero transition.
2. **0:45–1:35:** Add it to the cart. Open the cart, change the quantity, then return to the catalog to show the badge updates on another screen.
3. **1:35–2:20:** Switch to dark mode, completely quit the app, reopen it and show that both the theme and cart stay. Test this on the simulator before the defense.
4. **2:20–3:00:** Point to `context.watch` in `cart_button.dart`, `context.read` in `detail_screen.dart`, and `Product.fromJson` in the model. For the retry flow: turn network off, pull to refresh, then reconnect and tap «Қайта көру».

**Why watch and read?** Watch rebuilds the widget when the store changes. Read gets the store once for the button action.

**Why convert price with num?** JSON can send integers and decimals. Both are num, so both can be converted to a double.

**What stays offline?** The cart and theme. In HTTP mode the catalog needs a connection and shows Retry on failure; saved items remain accessible through the cart button. The default iOS bundled snapshot is available offline.

## Android and WhatsApp

With Android Studio and an emulator: `flutter devices`, then `flutter run -d <android-id>`.
On an actual phone, the browser build is separate from an installed iOS or Android build. Build and run each native target using its own SDK. A private hosted site may require sign-in; for a native REST demonstration, use an HTTPS catalog URL that returns the actual JSON without a login page.

The purchase button adds the item to the cart. The cart's WhatsApp button opens a prefilled order to the brand's WhatsApp. The buyer still chooses whether to send it.
