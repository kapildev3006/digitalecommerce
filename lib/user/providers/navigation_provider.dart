import 'package:flutter/material.dart';

class NavigationProvider with ChangeNotifier {
  int _currentIndex = 0;
  Map<String, dynamic>? _tabArguments;

  int get currentIndex => _currentIndex;
  Map<String, dynamic>? get tabArguments => _tabArguments;

  void setTab(int index, {Map<String, dynamic>? arguments}) {
    _currentIndex = index;
    _tabArguments = arguments;
    notifyListeners();
  }

  void clearTabArguments() {
    _tabArguments = null;
    notifyListeners();
  }
}
