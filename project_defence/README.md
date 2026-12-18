# Qumawear

Flutter storefront for a university defense. The brand is Qumawear; products and prices in USD come from the public [DummyJSON demo catalog](https://dummyjson.com/docs/products), not the brand's real inventory. There is no real checkout.

## Run on the Mac

Open this folder in Antigravity or VS Code. Install Flutter and Xcode if needed. In the terminal:

```sh
flutter pub get
open -a Simulator
flutter devices
flutter run -d <simulator-id>
```

Replace `<simulator-id>` with the iPhone device ID from the output. For a browser preview, use `flutter run -d chrome`.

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

1. **0:00–0:45:** Open the catalog. Explain that the products come from a REST API. Tap a product and show the Hero transition.
2. **0:45–1:35:** Add it to the cart. Open the cart, change the quantity, then return to the catalog to show the badge updates on another screen.
3. **1:35–2:20:** Switch to dark mode, completely quit the app, reopen it and show that both the theme and cart stay. Test this on the simulator before the defense.
4. **2:20–3:00:** Point to `context.watch` in `cart_button.dart`, `context.read` in `detail_screen.dart`, and `Product.fromJson` in the model. For the retry flow: turn network off, pull to refresh, then reconnect and tap «Повторить».

**Why watch and read?** Watch rebuilds the widget when the store changes. Read gets the store once for the button action.

**Why convert price with num?** JSON can send integers and decimals. Both are num, so both can be converted to a double.

**What stays offline?** The cart and theme. The catalog needs the internet; without it, the catalog shows Retry, and saved items remain accessible through the cart button.
