# Brand catalog handoff

Final images must be the owner's photographs or approved mockups. The logo
is expected at assets/brand/logo.png. A monochrome PNG with transparency works
on both themes. Product pictures can be bundled in assets/brand/ or provided
as HTTPS image URLs. Leave the demo catalog clearly labeled until the assets are
available.

The app reads a live HTTPS JSON catalog. Host your version as a static JSON
endpoint with CORS enabled. Run the app with:
flutter run --dart-define=QUMA_CATALOG_URL=https://.../products.json

Keep a single currency in the catalog. The demo is USD; the brand catalog
can use KZT. If changing currencies in a device used for the demo, clear the
old demo basket or reinstall the app before using the final catalog.
