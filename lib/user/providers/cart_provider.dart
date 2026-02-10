import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartListItem {
  final int id;
  final String name;
  final double price;
  int quantity;
  final String image;
  final String seller;

  CartListItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
    required this.image,
    required this.seller,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'quantity': quantity,
    'image': image,
    'seller': seller,
  };

  factory CartListItem.fromJson(Map<String, dynamic> json) => CartListItem(
    id: json['id'],
    name: json['name'],
    price: (json['price'] as num).toDouble(),
    quantity: json['quantity'],
    image: json['image'],
    seller: json['seller'],
  );
}

class CartProvider with ChangeNotifier {
  List<CartListItem> _items = [];
  String? _currentUserId;

  List<CartListItem> get items => [..._items];
  int get itemCount => _items.length;
  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);
  double get subtotal =>
      _items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  double get tax => subtotal * 0.18;

  Future<void> init(String? userId) async {
    _currentUserId = userId;
    await loadCart();
  }

  Future<void> loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String key = _currentUserId != null
          ? 'cart_$_currentUserId'
          : 'guest_cart';
      final String? cartData = prefs.getString(key);

      if (cartData != null) {
        final List<dynamic> decodedData = jsonDecode(cartData);
        _items = decodedData
            .map((item) => CartListItem.fromJson(item))
            .toList();
      } else {
        _items = [];
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading cart: $e');
    }
  }

  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encodedData = jsonEncode(
        _items.map((item) => item.toJson()).toList(),
      );
      final String key = _currentUserId != null
          ? 'cart_$_currentUserId'
          : 'guest_cart';
      await prefs.setString(key, encodedData);
    } catch (e) {
      debugPrint('Error saving cart: $e');
    }
  }

  void addItem({
    required int id,
    required String name,
    required double price,
    required String image,
    required String seller,
  }) {
    final index = _items.indexWhere((i) => i.id == id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(
        CartListItem(
          id: id,
          name: name,
          price: price,
          image: image,
          seller: seller,
        ),
      );
    }
    _saveCart();
    notifyListeners();
  }

  void addAll(List<Map<String, dynamic>> items) {
    for (var item in items) {
      final index = _items.indexWhere((i) => i.id == item['id']);
      if (index >= 0) {
        _items[index].quantity++;
      } else {
        _items.add(
          CartListItem(
            id: item['id'],
            name: item['name'],
            price: item['price'].toDouble(),
            image: item['image'],
            seller: item['seller'],
          ),
        );
      }
    }
    _saveCart();
    notifyListeners();
  }

  void removeItem(int id) {
    _items.removeWhere((i) => i.id == id);
    _saveCart();
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _saveCart();
    notifyListeners();
  }

  void clearCartOnLogout() {
    _currentUserId = null;
    loadCart(); // Load guest cart actions
  }

  void updateQuantity(int id, int change) {
    final index = _items.indexWhere((i) => i.id == id);
    if (index >= 0) {
      final newQuantity = _items[index].quantity + change;
      if (newQuantity > 0) {
        _items[index].quantity = newQuantity;
      } else {
        _items.removeAt(index);
      }
      _saveCart();
      notifyListeners();
    }
  }
}
