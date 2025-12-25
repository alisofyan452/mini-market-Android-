class Product {
  int? id;
  String name;
  int price;
  int stock;

  Product({this.id, required this.name, required this.price, required this.stock});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'stock': stock,
    };
  }
}
