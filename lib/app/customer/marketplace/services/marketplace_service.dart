import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/product_model.dart';

class MarketplaceService {
  static const String _baseUrl =
      'https://dummyjson.com/products/category/smartphones';

  static Future<List<Product>> fetchProducts() async {
    final response = await http.get(Uri.parse(_baseUrl));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonBody =
          json.decode(response.body);

      final List productsJson = jsonBody['products'];

      return productsJson
          .map((e) => Product.fromJson(e))
          .toList();
    } else {
      throw Exception('Gagal memuat data HP');
    }
  }
}
