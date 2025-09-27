import 'dart:convert';
import 'package:http/http.dart' as http;
import '../main.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8080/api';

  // Get all products
  static Future<List<Product>> getProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products'));

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data
            .map(
              (json) => Product(
                id: json['id'],
                name: json['name'],
                price: json['price'].toDouble(),
                imageUrl: json['image_url'],
                description: json['description'],
                rating: json['rating'].toDouble(),
                reviewCount: json['review_count'],
                category: json['category'],
              ),
            )
            .toList();
      } else {
        // If we can't connect to the backend, return empty list
        // This allows the app to work with hardcoded data as fallback
        return [];
      }
    } catch (error) {
      print('Error fetching products: $error');
      // Return empty list if there's an error
      // This allows the app to work with hardcoded data as fallback
      return [];
    }
  }

  // Get product by ID
  static Future<Product> getProductById(int id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products/$id'));

      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);
        return Product(
          id: data['id'],
          name: data['name'],
          price: data['price'].toDouble(),
          imageUrl: data['image_url'],
          description: data['description'],
          rating: data['rating'].toDouble(),
          reviewCount: data['review_count'],
          category: data['category'],
        );
      } else {
        throw Exception('Failed to load product');
      }
    } catch (error) {
      print('Error fetching product: $error');
      throw Exception('Failed to load product');
    }
  }

  // Get products by category
  static Future<List<Product>> getProductsByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/category/$category'),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data
            .map(
              (json) => Product(
                id: json['id'],
                name: json['name'],
                price: json['price'].toDouble(),
                imageUrl: json['image_url'],
                description: json['description'],
                rating: json['rating'].toDouble(),
                reviewCount: json['review_count'],
                category: json['category'],
              ),
            )
            .toList();
      } else {
        return [];
      }
    } catch (error) {
      print('Error fetching products by category: $error');
      return [];
    }
  }

  // Search products
  static Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/products/search/$query'),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        return data
            .map(
              (json) => Product(
                id: json['id'],
                name: json['name'],
                price: json['price'].toDouble(),
                imageUrl: json['image_url'],
                description: json['description'],
                rating: json['rating'].toDouble(),
                reviewCount: json['review_count'],
                category: json['category'],
              ),
            )
            .toList();
      } else {
        return [];
      }
    } catch (error) {
      print('Error searching products: $error');
      return [];
    }
  }

  // Create a new product
  static Future<Product> createProduct(Product product) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/products'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': product.name,
          'price': product.price,
          'image_url': product.imageUrl,
          'description': product.description,
          'rating': product.rating,
          'review_count': product.reviewCount,
          'category': product.category,
        }),
      );

      if (response.statusCode == 201) {
        Map<String, dynamic> data = json.decode(response.body);
        return Product(
          id: data['id'],
          name: data['name'],
          price: data['price'].toDouble(),
          imageUrl: data['image_url'],
          description: data['description'],
          rating: data['rating'].toDouble(),
          reviewCount: data['review_count'],
          category: data['category'],
        );
      } else {
        throw Exception('Failed to create product');
      }
    } catch (error) {
      print('Error creating product: $error');
      throw Exception('Failed to create product');
    }
  }

  // Update an existing product
  static Future<Product> updateProduct(Product product) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/products/${product.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'id': product.id,
          'name': product.name,
          'price': product.price,
          'image_url': product.imageUrl,
          'description': product.description,
          'rating': product.rating,
          'review_count': product.reviewCount,
          'category': product.category,
        }),
      );

      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);
        return Product(
          id: data['id'],
          name: data['name'],
          price: data['price'].toDouble(),
          imageUrl: data['image_url'],
          description: data['description'],
          rating: data['rating'].toDouble(),
          reviewCount: data['review_count'],
          category: data['category'],
        );
      } else {
        throw Exception('Failed to update product');
      }
    } catch (error) {
      print('Error updating product: $error');
      throw Exception('Failed to update product');
    }
  }

  // Delete a product
  static Future<void> deleteProduct(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/products/$id'));

      if (response.statusCode != 204) {
        throw Exception('Failed to delete product');
      }
    } catch (error) {
      print('Error deleting product: $error');
      throw Exception('Failed to delete product');
    }
  }
}
