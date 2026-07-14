class Product {
  final int id;
  final String title;
  final String brand;
  final double price;
  final String thumbnail;
  final String description;

  Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.price,
    required this.thumbnail,
    required this.description,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,

      title: json['title']?.toString() ?? 'Produk',

      brand: json['brand']?.toString() ?? '',

      price: json['price'] is num
          ? (json['price'] as num).toDouble()
          : double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,

      thumbnail: json['thumbnail']?.toString() ?? '',

      description: json['description']?.toString() ?? '',
    );
  }
}
