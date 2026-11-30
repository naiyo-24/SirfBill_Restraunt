class CustomerCartItem {
  final String itemId;
  final String name;
  final double basePrice;
  final List<Map<String, dynamic>> addons;
  int quantity;

  CustomerCartItem({
    required this.itemId,
    required this.name,
    required this.basePrice,
    this.addons = const [],
    this.quantity = 1,
  });

  /// Unique cart key to differentiate identical items with different add-ons
  String get cartKey {
    if (addons.isEmpty) return itemId;
    final addonNames = addons.map((a) => (a['name'] ?? '').toString()).toList()..sort();
    return '${itemId}_${addonNames.join(",")}';
  }

  double get addonsUnitPrice {
    double sum = 0.0;
    for (final a in addons) {
      sum += double.tryParse((a['price'] ?? 0).toString()) ?? 0.0;
    }
    return sum;
  }

  double get unitPrice => basePrice + addonsUnitPrice;

  double get totalPrice => unitPrice * quantity;

  String get formattedBreakup {
    if (addons.isEmpty) return '₹${unitPrice.toStringAsFixed(0)}';
    final addonsSum = addonsUnitPrice;
    return '₹${unitPrice.toStringAsFixed(0)} (₹${basePrice.toStringAsFixed(0)}+₹${addonsSum.toStringAsFixed(0)})';
  }

  String get addonsDescription {
    if (addons.isEmpty) return '';
    return addons.map((a) {
      final name = a['name'] ?? 'Extra';
      final price = double.tryParse((a['price'] ?? 0).toString()) ?? 0.0;
      return '+$name (+₹${price.toStringAsFixed(0)})';
    }).join(', ');
  }

  Map<String, dynamic> toOrderLineJson() {
    return {
      'item_id': itemId,
      'name': name,
      'quantity': quantity,
      'unit_price': basePrice,
      'modifiers': addons.map((a) {
        return {
          'modifier_option_id': (a['id'] != null && a['id'].toString().length > 10)
              ? a['id'].toString()
              : '00000000-0000-0000-0000-000000000000',
          'name': a['name']?.toString() ?? 'Extra',
          'price': double.tryParse((a['price'] ?? 0).toString()) ?? 0.0,
        };
      }).toList(),
    };
  }
}
