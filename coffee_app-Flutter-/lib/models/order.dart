class Order {
  const Order({
    required this.id,
    required this.reference,
    required this.status,
    required this.createdAt,
    required this.price,
  });

  final String id;
  final String reference;
  final String status;
  final int createdAt;
  final num price;

  factory Order.fromJson(Map<String, dynamic> json) {
    final id = (json['_id'] ?? json['id'] ?? '').toString();
    final reference = (json['reference'] ?? '').toString();
    final status = (json['status'] ?? '').toString();

    final createdAtRaw = json['createdAt'];
    final createdAt = createdAtRaw is int
        ? createdAtRaw
        : int.tryParse(createdAtRaw?.toString() ?? '') ?? 0;

    final priceRaw = json['price'];
    final num price = priceRaw is num ? priceRaw : num.tryParse(priceRaw?.toString() ?? '') ?? 0;

    return Order(
      id: id,
      reference: reference,
      status: status,
      createdAt: createdAt,
      price: price,
    );
  }
}
