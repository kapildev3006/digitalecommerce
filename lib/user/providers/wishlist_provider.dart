import 'package:flutter/material.dart';
import '../services/wishlist_service.dart';

class WishlistProvider with ChangeNotifier {
  final WishlistService _wishlistService = WishlistService();
  List<Map<String, dynamic>> _wishlistItems = [];
  bool _isLoading = false;
  String? _token;

  List<Map<String, dynamic>> get items => _wishlistItems;
  int get itemCount => _wishlistItems.length;
  bool get isLoading => _isLoading;

  void update(String? token) {
    if (_token != token) {
      _token = token;
      if (_token != null) {
        fetchWishlist();
      } else {
        _wishlistItems = [];
        notifyListeners();
      }
    }
  }

  Future<void> fetchWishlist() async {
    if (_token == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final List<dynamic> data = await _wishlistService.getWishlist(_token!);
      _wishlistItems = data.map((item) {
        // Map backend product model to frontend expectations if necessary
        return {
          'id': item['_id'],
          'name': item['name'],
          'price': item['price'].toDouble(),
          'originalPrice': (item['originalPrice'] ?? item['price']).toDouble(),
          'rating': (item['rating'] ?? 0.0).toDouble(),
          'reviews': item['numReviews'] ?? 0,
          'image': item['image'],
          'category': item['category'],
          'seller': item['seller'] ?? 'Digital Store',
        };
      }).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Error fetching wishlist: $e');
    }
  }

  Future<void> addItem(Map<String, dynamic> item) async {
    if (_token == null) return;

    try {
      // Optimistic UI update
      if (!_wishlistItems.any((element) => element['id'] == item['id'])) {
        _wishlistItems.add(item);
        notifyListeners();
      }

      await _wishlistService.addToWishlist(_token!, item['id'].toString());
    } catch (e) {
      // Revert if failed
      _wishlistItems.removeWhere((element) => element['id'] == item['id']);
      notifyListeners();
      debugPrint('Error adding to wishlist: $e');
    }
  }

  Future<void> removeItem(String id) async {
    if (_token == null) return;

    final removedItem = _wishlistItems.firstWhere((item) => item['id'] == id);
    final index = _wishlistItems.indexOf(removedItem);

    try {
      // Optimistic UI update
      _wishlistItems.removeAt(index);
      notifyListeners();

      await _wishlistService.removeFromWishlist(_token!, id);
    } catch (e) {
      // Revert if failed
      _wishlistItems.insert(index, removedItem);
      notifyListeners();
      debugPrint('Error removing from wishlist: $e');
    }
  }

  bool isInWishlist(String id) {
    return _wishlistItems.any((item) => item['id'] == id);
  }

  void clearWishlist() {
    _wishlistItems.clear();
    notifyListeners();
  }
}
