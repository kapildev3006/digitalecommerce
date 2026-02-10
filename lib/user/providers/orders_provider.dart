import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class OrdersProvider with ChangeNotifier {
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = false;

  List<Map<String, dynamic>> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<void> fetchMyOrders() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.get(
        Uri.parse('http://localhost:5000/api/orders/myorders'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> ordersData = json.decode(response.body);
        _orders = ordersData.map((order) {
          double total = 0.0;
          if (order['totalPrice'] != null) {
            total = (order['totalPrice'] as num).toDouble();
          }

          String status = order['orderStatus'] ?? 'Pending';
          // normalize status case if needed

          List<Map<String, dynamic>> products = [];
          if (order['orderItems'] != null) {
            products = (order['orderItems'] as List)
                .map((item) {
                  return {
                    'name': item['name'],
                    'image': item['image'],
                    'price': item['price'],
                    'qty': item['qty'],
                  };
                })
                .toList()
                .cast<Map<String, dynamic>>();
          }

          Color statusColor = const Color(
            0xFFFFB347,
          ); // Default processing/pending
          IconData statusIcon = Icons.sync;

          if (status == 'Delivered') {
            statusColor = const Color(0xFF2DD4BF);
            statusIcon = Icons.check_circle;
          } else if (status == 'Cancelled') {
            statusColor = const Color(0xFF6366F1);
            statusIcon = Icons.cancel;
          } else if (status == 'Shipped') {
            statusColor = const Color(0xFFF43F5E);
            statusIcon = Icons.local_shipping;
          }

          String date = '';
          if (order['createdAt'] != null) {
            // Simpler formatting or use intl if available, for now just substring
            date = order['createdAt'].toString().substring(0, 10);
          }

          return {
            'id': order['_id'] ?? '',
            'status': status,
            'date': date,
            'time': '', // Backend might not send formatted time
            'items': products.length,
            'total': total,
            'color': statusColor,
            'icon': statusIcon,
            'products': products,
            'originalData': order, // Keep original data for details if needed
          };
        }).toList();
      } else {
        throw Exception('Failed to load orders');
      }
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      _orders = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createOrder(Map<String, dynamic> orderData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Not authenticated');
      }

      final response = await http.post(
        Uri.parse('http://localhost:5000/api/orders'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(orderData),
      );

      if (response.statusCode == 201) {
        // Order created successfully, refresh list
        await fetchMyOrders();
      } else {
        throw Exception('Failed to create order');
      }
    } catch (e) {
      debugPrint('Error creating order: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Map<String, dynamic>> getFilteredOrders(String status) {
    if (status == 'All') return _orders;
    return _orders.where((order) => order['status'] == status).toList();
  }

  Map<String, dynamic>? getOrderById(String id) {
    if (_orders.isEmpty) return null;
    try {
      return _orders.firstWhere((order) => order['id'] == id);
    } catch (e) {
      return null;
    }
  }
}
