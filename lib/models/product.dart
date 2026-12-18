
class Product {
  final String id;
  final String name;
  final String category;
  final String? weight;
  final double price;
  final String? image;
  final String description;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    this.weight,
    required this.price,
    this.image,
    required this.description,
  });

  // Convert JSON data into a Product object
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      weight: json['weight'] as String?,
      price: (json['price'] as num).toDouble(),
      image: json['image'] as String?,
      description: json['description'] as String,
    );
  }

  // Convert Product object into JSON data
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'weight': weight,
      'price': price,
      'image': image,
      'description': description,
    };
  }
}
