import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String baseUrl =
      'https://crud-api-ostad-live.onrender.com/api/v1';

  // GET - Read all products
  static Future<List<Product>> getProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl/ReadProduct'),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      List<dynamic> data;

      if (decoded is List) {
        data = decoded;
      } else if (decoded is Map && decoded['data'] is List) {
        data = decoded['data'];
      } else if (decoded is Map &&
          decoded['data']?['data'] is List) {
        data = decoded['data']['data'];
      } else {
        throw Exception('Unexpected response format');
      }

      return data
          .map((item) => Product.fromJson(item))
          .toList();
    } else {
      throw Exception(
        'Failed to load products: ${response.statusCode}',
      );
    }
  }

  // POST - Create product
  static Future<void> createProduct(Product product) async {
    final response = await http.post(
      Uri.parse('$baseUrl/CreateProduct'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(product.toJson()),
    );

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception(
        'Failed to create product: ${response.statusCode}',
      );
    }
  }

  // POST - Update product
  // The provided API uses POST for updating.
  static Future<void> updateProduct(Product product) async {
    if (product.id == null) {
      throw Exception('Product ID is missing');
    }

    final response = await http.post(
      Uri.parse(
        '$baseUrl/UpdateProduct/${product.id}',
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(product.toJson()),
    );

    if (response.statusCode != 200 &&
        response.statusCode != 201) {
      throw Exception(
        'Failed to update product: ${response.statusCode}',
      );
    }
  }

  // GET - Delete product
  // The provided API uses GET for deleting.
  static Future<void> deleteProduct(String id) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/DeleteProduct/$id',
      ),
    );

    if (response.statusCode != 200 &&
        response.statusCode != 204) {
      throw Exception(
        'Failed to delete product: ${response.statusCode}',
      );
    }
  }
}
