import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationProvider with ChangeNotifier {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = false;

  List<Map<String, dynamic>> get notifications => [..._notifications];
  bool get isLoading => _isLoading;

  int get unreadCount =>
      _notifications.where((n) => n['isRead'] == false).length;

  Future<void> loadNotifications() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        _notifications = [];
        return;
      }

      final response = await http.get(
        Uri.parse('http://localhost:5000/api/notifications'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _notifications = data.map((n) {
          IconData icon;
          Color color;

          switch (n['type']) {
            case 'Order':
              icon = Icons.shopping_bag;
              color = const Color(0xFF2DD4BF);
              break;
            case 'Offer':
              icon = Icons.local_offer;
              color = const Color(0xFF6366F1);
              break;
            case 'System':
              icon = Icons.system_update;
              color = const Color(0xFFFFB347);
              break;
            default:
              icon = Icons.notifications;
              color = const Color(0xFFF43F5E);
          }

          return {
            'id': n['_id'],
            'type': n['type'],
            'icon': icon,
            'color': color,
            'title': n['title'],
            'message': n['message'],
            'time': _formatTime(n['createdAt']),
            'isRead': n['isRead'] ?? false,
            'relatedId': n['relatedId'],
          };
        }).toList();
      }
    } catch (e) {
      debugPrint('Error loading notifications: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _formatTime(String? createdAt) {
    if (createdAt == null) return 'Just now';
    try {
      final date = DateTime.parse(createdAt);
      final diff = DateTime.now().difference(date);

      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Just now';
    }
  }

  void addNotification(Map<String, dynamic> notification) {
    // Check if notification already exists (by ID) to avoid duplicates from socket
    final exists = _notifications.any((n) => n['id'] == notification['id']);
    if (!exists) {
      _notifications.insert(0, {
        ...notification,
        'time': 'Just now', // Real-time
        'isRead': false,
      });
      notifyListeners();
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token == null) return;

      final response = await http.put(
        Uri.parse('http://localhost:5000/api/notifications/$id/read'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final index = _notifications.indexWhere((n) => n['id'] == id);
        if (index != -1) {
          _notifications[index]['isRead'] = true;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }

  void markAllAsRead() {
    for (var n in _notifications) {
      n['isRead'] = true;
    }
    notifyListeners();
  }

  void clearNotifications() {
    _notifications = [];
    notifyListeners();
  }
}
