import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/navigation_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import 'home_screen.dart';
import 'products_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'reels_screen.dart';
import 'wishlist_screen.dart';
import 'wallet_screen.dart';
import 'orders_screen.dart';
import 'downloads_screen.dart';
import 'settings_screen.dart';
import 'product_detail_screen.dart';
import 'category_screen.dart';
import 'notifications_screen.dart';
import 'edit_profile_screen.dart';
import 'order_detail_screen.dart';
import 'order_success_screen.dart';
import 'checkout_screen.dart';
import '../services/notification_service.dart';
import '../utils/app_navigator.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  static void jumpToTab(
    BuildContext context,
    int index, {
    Map<String, dynamic>? arguments,
  }) {
    Provider.of<NavigationProvider>(
      context,
      listen: false,
    ).setTab(index, arguments: arguments);
  }

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;
  String? _currentRouteName;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService().init(context);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.isAuthenticated) {
        Provider.of<NotificationProvider>(
          context,
          listen: false,
        ).loadNotifications();
      }
    });
  }

  void onTap(int index) async {
    // Authorize Account (3), and More (4)
    if (index == 3 || index == 4) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (!authProvider.isAuthenticated) {
        final result = await Navigator.of(
          context,
          rootNavigator: true,
        ).pushNamed('/login', arguments: {'returnResult': true});
        if (result != true) return;
        if (!mounted) return;
      }
    }

    if (index == 4) {
      _showMoreMenu();
      return;
    }

    Provider.of<NavigationProvider>(context, listen: false).setTab(index);
  }

  Future<void> _protectedNavigate(
    String routeName, {
    Map<String, dynamic>? arguments,
  }) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isAuthenticated) {
      final result = await Navigator.of(
        context,
        rootNavigator: true,
      ).pushNamed('/login', arguments: {'returnResult': true});
      if (result != true) return;
    }
    AppNavigator.pushNamed(routeName, arguments: arguments);
  }

  void _onTabChanged(int index, {Map<String, dynamic>? arguments}) {
    if (_currentIndex == index && (arguments == null || arguments.isEmpty)) {
      AppNavigator.popUntil((route) => route.isFirst);
    } else {
      setState(() {
        _currentIndex = index;
      });
      String route = '/home';
      switch (index) {
        case 0:
          route = '/home';
          break;
        case 1:
          route = '/products';
          break;
        case 2:
          route = '/cart';
          break;
        case 3:
          route = '/profile';
          break;
      }
      AppNavigator.pushReplacementNamed(route, arguments: arguments);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NavigationProvider>(
      builder: (context, nav, child) {
        final currentIndex = nav.currentIndex;

        // Auto-navigate when index changes from outside
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_currentIndex != currentIndex || nav.tabArguments != null) {
            final args = nav.tabArguments;
            if (args != null) nav.clearTabArguments();
            _onTabChanged(currentIndex, arguments: args);
          }
        });

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;
            final bool canPop = AppNavigator.mainState?.canPop() ?? false;
            if (canPop) {
              AppNavigator.mainState?.pop();
            } else if (currentIndex != 0) {
              nav.setTab(0);
            }
          },
          child: Scaffold(
            body: Navigator(
              key: AppNavigator.mainNavigatorKey,
              initialRoute: '/home',
              onGenerateRoute: (settings) {
                Widget page;
                switch (settings.name) {
                  case '/home':
                    page = HomeScreen();
                    break;
                  case '/products':
                    page = ProductsScreen();
                    break;
                  case '/cart':
                    page = const CartScreen();
                    break;
                  case '/profile':
                    page = const ProfileScreen();
                    break;
                  case '/categories':
                    page = const CategoryScreen();
                    break;
                  case '/product-detail':
                    page = const ProductDetailScreen();
                    break;
                  case '/reels':
                    page = const ReelsScreen();
                    break;
                  case '/wishlist':
                    page = const WishlistScreen();
                    break;
                  case '/wallet':
                    page = const WalletScreen();
                    break;
                  case '/orders':
                    page = const OrdersScreen();
                    break;
                  case '/downloads':
                    page = const DownloadsScreen();
                    break;
                  case '/notifications':
                    page = const NotificationsScreen();
                    break;
                  case '/settings':
                    page = const SettingsScreen();
                    break;
                  case '/edit-profile':
                    page = const EditProfileScreen();
                    break;
                  case '/order-detail':
                    page = const OrderDetailScreen();
                    break;
                  case '/order-success':
                    page = const OrderSuccessScreen();
                    break;
                  case '/checkout':
                    page = const CheckoutScreen();
                    break;
                  default:
                    page = HomeScreen();
                }
                return MaterialPageRoute(
                  builder: (context) {
                    // Update route name for highlight logic
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_currentRouteName != settings.name) {
                        setState(() {
                          _currentRouteName = settings.name;
                        });
                      }
                    });
                    return page;
                  },
                  settings: settings,
                );
              },
            ),
            bottomNavigationBar: _buildBottomBar(),
          ),
        );
      },
    );
  }

  Widget _buildBottomBar() {
    int displayIndex = _currentIndex;

    // Override highlight for product detail to show Shop tab
    if (_currentRouteName == '/product-detail') {
      displayIndex = 1;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFF43F5E),
        unselectedItemColor: const Color(0xFF64748B),
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
        selectedIconTheme: const IconThemeData(size: 28),
        unselectedIconTheme: const IconThemeData(size: 24),
        currentIndex: displayIndex,
        elevation: 0,
        backgroundColor: Colors.white,
        onTap: onTap,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            activeIcon: Icon(Icons.shopping_bag_rounded),
            label: 'Shop',
          ),
          BottomNavigationBarItem(
            icon: Consumer<CartProvider>(
              builder: (context, cart, child) {
                return Badge(
                  label: Text(cart.totalItems.toString()),
                  isLabelVisible: cart.totalItems > 0,
                  backgroundColor: const Color(0xFF6366F1),
                  child: const Icon(Icons.shopping_cart_outlined),
                );
              },
            ),
            activeIcon: Consumer<CartProvider>(
              builder: (context, cart, child) {
                return Badge(
                  label: Text(cart.totalItems.toString()),
                  isLabelVisible: cart.totalItems > 0,
                  backgroundColor: const Color(0xFF6366F1),
                  child: const Icon(Icons.shopping_cart_rounded),
                );
              },
            ),
            label: 'Cart',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Account',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.more_horiz),
            label: 'More',
          ),
        ],
      ),
    );
  }

  void _showMoreMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              'Explore More',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 30),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              childAspectRatio: 0.9,
              children: [
                _buildMenuItem(
                  Icons.play_circle_outline,
                  'Reels',
                  const Color(0xFFF43F5E),
                  () {
                    Navigator.pop(context);
                    AppNavigator.pushNamed('/reels');
                  },
                ),
                _buildMenuItem(
                  Icons.favorite_outline,
                  'Wishlist',
                  const Color(0xFF6366F1),
                  () {
                    Navigator.pop(context);
                    _protectedNavigate('/wishlist');
                  },
                ),
                _buildMenuItem(
                  Icons.account_balance_wallet_outlined,
                  'Wallet',
                  const Color(0xFF2DD4BF),
                  () {
                    Navigator.pop(context);
                    _protectedNavigate('/wallet');
                  },
                ),
                _buildMenuItem(
                  Icons.history,
                  'Orders',
                  const Color(0xFFFFB347),
                  () {
                    Navigator.pop(context);
                    _protectedNavigate('/orders');
                  },
                ),
                _buildMenuItem(
                  Icons.download_for_offline_outlined,
                  'Downloads',
                  const Color(0xFF92A8D1),
                  () {
                    Navigator.pop(context);
                    _protectedNavigate('/downloads');
                  },
                ),
                _buildMenuItem(
                  Icons.settings_outlined,
                  'Settings',
                  const Color(0xFF607D8B),
                  () {
                    Navigator.pop(context);
                    AppNavigator.pushNamed('/settings');
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}
