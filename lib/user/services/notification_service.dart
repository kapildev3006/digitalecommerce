import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:overlay_support/overlay_support.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../utils/app_navigator.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  late io.Socket _socket;
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  BuildContext? _context;

  void init(BuildContext context) {
    _context = context;
    _initLocalNotifications();
    _initSocket();
  }

  void _initLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _handleNotificationClick(response.payload);
      },
    );
  }

  void _initSocket() {
    if (_context == null) return;
    final authProvider = Provider.of<AuthProvider>(_context!, listen: false);
    if (authProvider.user == null) return;

    // Use localhost for Web, 10.0.2.2 for Android emulator
    const String socketUrl = 'http://localhost:5000';

    _socket = io.io(socketUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
    });

    _socket.onConnect((_) {
      debugPrint('Connected to Socket.io');
      _socket.emit('join', authProvider.user!.id);
    });

    _socket.on('notification', (data) {
      debugPrint('Received notification: $data');

      // 1. Update NotificationProvider
      final notificationProvider = Provider.of<NotificationProvider>(
        _context!,
        listen: false,
      );

      IconData icon;
      Color color;

      switch (data['type']) {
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

      notificationProvider.addNotification({
        'id': data['_id'],
        'type': data['type'],
        'icon': icon,
        'color': color,
        'title': data['title'],
        'message': data['message'],
        'relatedId': data['relatedId'],
      });

      // 2. Show In-App Pop (Overlay)
      _showInAppNotification(data);

      // 3. Show System Notification (for background/tray)
      _showLocalNotification(data);
    });

    _socket.onDisconnect((_) => debugPrint('Disconnected from Socket.io'));
  }

  void _showInAppNotification(dynamic data) {
    showSimpleNotification(
      GestureDetector(
        onTap: () {
          AppNavigator.handleNotificationNavigation(data);
          OverlaySupportEntry.of(_context!)?.dismiss();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data['title'] ?? 'Notification',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              data['message'] ?? '',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
      background: const Color(0xFFF43F5E),
      duration: const Duration(seconds: 4),
      trailing: IconButton(
        icon: const Icon(Icons.close, color: Colors.white),
        onPressed: () {
          OverlaySupportEntry.of(_context!)?.dismiss();
        },
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  void _showLocalNotification(dynamic data) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'digital_ecommerce_channel',
          'Digital Ecommerce Notifications',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'ticker',
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await _notificationsPlugin.show(
      id: DateTime.now().millisecond % 100000,
      title: data['title'],
      body: data['message'],
      notificationDetails: platformChannelSpecifics,
      payload: jsonEncode(data),
    );
  }

  static void _handleNotificationClick(String? payload) {
    if (payload == null) return;
    try {
      final data = jsonDecode(payload);
      AppNavigator.handleNotificationNavigation(data);
    } catch (e) {
      debugPrint('Error handling notification click: $e');
    }
  }

  void dispose() {
    _socket.dispose();
  }
}
