class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.imageAsset,
    this.currency = 'USD',
    this.priceOnRequest = false,
    this.kind = 'shirt',
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final String imageUrl;
  final String? imageAsset;
  final String currency;
  final bool priceOnRequest;
  final String kind;
  bool get originalIsBack => const {1086, 1011, 1022, 1104}.contains(id);

  String? get alternateMockup {
    if (kind != 'shirt' || imageAsset == null) return null;
    if (id == 1104) return 'assets/brand/front-nan.webp';
    if (originalIsBack) return 'assets/brand/front-collection.webp';
    const white = {1103, 1105, 1107, 1109, 1110, 1111, 1112};
    return white.contains(id)
        ? 'assets/brand/back-white.webp'
        : 'assets/brand/back-black.webp';
  }

  String get displayPrice =>
      priceOnRequest ? 'Бағасын сұрау' : priceLabel(price, currency: currency);

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      price: (json['price'] as num).toDouble(),
      imageUrl: json['thumbnail'] as String? ?? '',
      imageAsset: json['imageAsset'] as String?,
      currency: json['currency'] as String? ?? 'USD',
      priceOnRequest: json['priceOnRequest'] == true,
      kind: json['kind'] as String? ?? 'shirt',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'thumbnail': imageUrl,
        'imageAsset': imageAsset,
        'currency': currency,
        'priceOnRequest': priceOnRequest,
        'kind': kind,
      };
}

String priceLabel(double price, {String currency = 'USD'}) {
  if (currency == 'KZT') {
    final digits = price.round().toString();
    final grouped = digits.replaceAllMapped(
      RegExp(r'\d(?=(\d{3})+$)'),
      (match) => "${match[0]} ",
    );
    return '$grouped ₸';
  }
  return '\$${price.toStringAsFixed(2)}';
}
