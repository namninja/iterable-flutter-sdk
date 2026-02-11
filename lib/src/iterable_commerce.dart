/// Represents a commerce item for tracking purchases
class CommerceItem {
  /// Unique identifier for the item
  final String id;

  /// Name of the item
  final String name;

  /// Price of the item
  final double price;

  /// Quantity of the item
  final int quantity;

  /// SKU of the item
  final String? sku;

  /// Description of the item
  final String? description;

  /// URL of the item
  final String? url;

  /// Image URL of the item
  final String? imageUrl;

  /// Categories of the item
  final List<String>? categories;

  /// Additional data fields
  final Map<String, dynamic>? dataFields;

  const CommerceItem({
    required this.id,
    required this.name,
    required this.price,
    required this.quantity,
    this.sku,
    this.description,
    this.url,
    this.imageUrl,
    this.categories,
    this.dataFields,
  });

  /// Create a commerce item from a map
  factory CommerceItem.fromMap(Map<String, dynamic> map) {
    return CommerceItem(
      id: map['id'] as String,
      name: map['name'] as String,
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] as int,
      sku: map['sku'] as String?,
      description: map['description'] as String?,
      url: map['url'] as String?,
      imageUrl: map['imageUrl'] as String?,
      categories: (map['categories'] as List<dynamic>?)?.cast<String>(),
      dataFields: map['dataFields'] as Map<String, dynamic>?,
    );
  }

  /// Convert the commerce item to a map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
      if (sku != null) 'sku': sku,
      if (description != null) 'description': description,
      if (url != null) 'url': url,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (categories != null) 'categories': categories,
      if (dataFields != null) 'dataFields': dataFields,
    };
  }

  @override
  String toString() {
    return 'CommerceItem(id: $id, name: $name, price: $price, quantity: $quantity)';
  }
}
