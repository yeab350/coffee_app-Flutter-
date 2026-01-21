class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    this.description,
  });

  final String id;
  final String name;
  final num price;
  final String? imageUrl;
  final String? description;

  factory Product.fromJson(Map<String, dynamic> json) {
    // Be tolerant: different APIs use different field names.
    final id = (json['id'] ?? json['_id'] ?? '').toString();
    final name = (json['name'] ?? json['title'] ?? '').toString();

    final dynamic rawPrice = json['price'] ?? json['pricePerKg'] ?? json['amount'];
    final num price = rawPrice is num ? rawPrice : num.tryParse(rawPrice?.toString() ?? '') ?? 0;

    final imageUrl = (json['imageUrl'] ?? json['image'] ?? json['imageSrc'])?.toString();
    final description = (json['description'] ?? json['story'])?.toString();

    return Product(
      id: id,
      name: name,
      price: price,
      imageUrl: imageUrl,
      description: description,
    );
  }
}
