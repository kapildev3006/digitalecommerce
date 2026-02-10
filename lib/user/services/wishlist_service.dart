import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';

class WishlistService {
  final String baseUrl = AuthService.baseUrl;

  Future<List<dynamic>> getWishlist(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/wishlist'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load wishlist');
      }
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }

  Future<void> addToWishlist(String token, String productId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/users/wishlist'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'productId': productId}),
      );

      if (response.statusCode != 201) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add to wishlist');
      }
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }

  Future<void> removeFromWishlist(String token, String productId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/users/wishlist/$productId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to remove from wishlist');
      }
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }
}
