# Qumawear

A Flutter shop for T-shirts and stickers. The app is in Kazakh. You can open a product, look at photos, add it to the cart, and open your order in WhatsApp.

## Screenshots

| Catalog | Product | Cart |
| --- | --- | --- |
| <img src="docs/screenshots/catalog.png" width="210" alt="Catalog"> | <img src="docs/screenshots/product.png" width="210" alt="Product"> | <img src="docs/screenshots/cart.png" width="210" alt="Cart"> |

## Run the app

From this folder:

```sh
flutter pub get
flutter devices
flutter run -d DEVICE_ID
```

For an iPhone build that opens without the terminal, use `flutter run --release -d DEVICE_ID`.

## How it works

- `main.dart` starts the app and sets up Provider.
- `models/` holds product and cart data. `Product.fromJson` reads each product.
- `screens/` has the catalog, product page, and cart. Navigator opens the pages.
- `widgets/` has the shared buttons and the photo gallery.
- `providers/shop_store.dart` updates the cart count and saves the cart and theme.
- `services/catalog_api.dart` loads products from the [catalog API](https://qumawear-catalog.sabaq-claude.workers.dev/products). If it fails, you can try again.
- [`api/worker.mjs`](api/worker.mjs) is the Cloudflare code for `GET /products`. It reads the product list in [`web/catalog.json`](web/catalog.json).

T-shirts cost ₸14,990. The sticker pack costs ₸1,500. The cart opens a message in WhatsApp. It does not send the message or take payment.

## Quick check

Open a product, swipe its photos, and add it to the cart. Change the theme, close the app fully, and reopen it. The cart and theme should still be there. To check the code, run `flutter analyze` and `flutter test`.
