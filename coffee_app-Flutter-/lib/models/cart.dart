import 'package:flutter/foundation.dart';

class CartBlend {
  const CartBlend({required this.coffeeId, required this.name, required this.weightKg});

  final String coffeeId;
  final String name;
  final double weightKg;

  Map<String, dynamic> toJson() => {
        'coffeeId': coffeeId,
        'name': name,
        'weight': weightKg,
      };
}

class CartItem {
  const CartItem({
    required this.id,
    required this.createdAt,
    required this.roastId,
    required this.roastLabel,
    required this.bagSizeKg,
    required this.blend,
    required this.price,
  });

  final String id;
  final int createdAt;
  final String roastId;
  final String roastLabel;
  final double bagSizeKg;
  final List<CartBlend> blend;
  final double price;

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt,
        'roastId': roastId,
        'roastLabel': roastLabel,
        'bagSize': bagSizeKg,
        'blend': blend.map((b) => b.toJson()).toList(),
        'price': price,
      };
}

class CartModel extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get count => _items.length;

  double get total => _items.fold<double>(0, (sum, item) => sum + item.price);

  void add(CartItem item) {
    _items.insert(0, item);
    notifyListeners();
  }

  void remove(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
