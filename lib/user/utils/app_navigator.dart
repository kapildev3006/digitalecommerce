import 'package:flutter/material.dart';

class AppNavigator {
  // Key for the root MaterialApp navigator
  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  // Key for the nested navigator inside MainLayout
  static final GlobalKey<NavigatorState> mainNavigatorKey =
      GlobalKey<NavigatorState>();

  // Helper to get root navigator state
  static NavigatorState? get rootState => rootNavigatorKey.currentState;

  // Helper to get main navigator state (inner)
  static NavigatorState? get mainState => mainNavigatorKey.currentState;

  // Convenience getter for the most relevant state
  static NavigatorState? get state => mainState ?? rootState;

  // Uses mainState as default for navigation within the shell
  static Future<T?>? pushNamed<T>(String routeName, {Object? arguments}) {
    return (mainState ?? rootState)?.pushNamed<T>(
      routeName,
      arguments: arguments,
    );
  }

  static Future<T?>? pushReplacementNamed<T, TO>(
    String routeName, {
    Object? arguments,
    TO? result,
  }) {
    return (mainState ?? rootState)?.pushReplacementNamed<T, TO>(
      routeName,
      arguments: arguments,
      result: result,
    );
  }

  static void pop<T>([T? result]) {
    (mainState ?? rootState)?.pop<T>(result);
  }

  static void popUntil(RoutePredicate predicate) {
    (mainState ?? rootState)?.popUntil(predicate);
  }

  static void handleNotificationNavigation(dynamic data) {
    if (data == null) return;

    // Notification navigation usually needs to happen at the product/order level
    // If we are in the main layout, we should use the main navigator
    final navigator = mainState ?? rootState;
    if (navigator == null) return;

    final String? type = data['type'];
    final String? relatedId = data['relatedId'];

    if (type == 'Order' && relatedId != null) {
      navigator.pushNamed('/order-detail', arguments: {'orderId': relatedId});
    } else {
      navigator.pushNamed('/notifications');
    }
  }
}
