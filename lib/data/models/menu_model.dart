class Menu {
  String id;
  String name;
  String category;
  double price;
  bool isAvailable;

  Menu({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.isAvailable = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'is_available': isAvailable ? 1 : 0,
    };
  }

  factory Menu.fromMap(Map<String, dynamic> map) {
    return Menu(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      price: map['price'],
      isAvailable: map['is_available'] == 1,
    );
  }

  String get formattedPrice {
    return 'Rp ${price.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}
