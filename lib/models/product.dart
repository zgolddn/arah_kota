class Product {
  final int? id;
  final String name;
  final int price;
  final String category;

  Product({this.id, required this.name, required this.price, required this.category});

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      price: json['price'],
      category: json['category'] ?? 'Umum',
    );
  }
}