import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:overlay_support/overlay_support.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'user/providers/auth_provider.dart';
import 'user/providers/cart_provider.dart';
import 'user/providers/navigation_provider.dart';
import 'user/providers/orders_provider.dart';
import 'user/providers/wishlist_provider.dart';
import 'user/providers/reviews_provider.dart';
import 'user/providers/notification_provider.dart';
import 'user/screens/splash_screen.dart';
import 'user/screens/onboarding_screen.dart';
import 'user/screens/auth/login_screen.dart';
import 'user/screens/auth/register_screen.dart';
import 'user/screens/main_layout.dart';
import 'user/screens/edit_profile_screen.dart';
import 'user/screens/reviews_screen.dart';
import 'user/screens/order_detail_screen.dart';
import 'user/screens/notifications_screen.dart';
import 'user/screens/checkout_screen.dart';
import 'user/screens/order_success_screen.dart';
import 'user/utils/app_navigator.dart';

import 'package:flutter_web_plugins/url_strategy.dart';

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  // Load saved theme preference
  final prefs = await SharedPreferences.getInstance();
  final isDarkMode = prefs.getBool('isDarkMode') ?? false;
  themeNotifier.value = isDarkMode ? ThemeMode.dark : ThemeMode.light;

  // Ensure status bar and bottom navigation bar are visible
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );

  // Set default status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
          create: (_) => CartProvider(),
          update: (_, auth, cart) {
            cart!.init(auth.user?.id);
            return cart;
          },
        ),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => OrdersProvider()),
        ChangeNotifierProxyProvider<AuthProvider, WishlistProvider>(
          create: (_) => WishlistProvider(),
          update: (_, auth, wishlist) {
            wishlist!.update(auth.user?.token);
            return wishlist;
          },
        ),
        ChangeNotifierProvider(create: (_) => ReviewsProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeNotifier,
        builder: (context, currentMode, child) {
          return OverlaySupport.global(
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              navigatorKey: AppNavigator.rootNavigatorKey,
              title: 'Digital Ecommerce',
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFFF43F5E),
                  brightness: Brightness.light,
                ),
                useMaterial3: true,
                textTheme: const TextTheme(
                  displayLarge: TextStyle(
                    color: Color(0xFF0F172A),
                    fontWeight: FontWeight.bold,
                  ),
                  bodyLarge: TextStyle(color: Color(0xFF0F172A)),
                  bodyMedium: TextStyle(color: Color(0xFF64748B)),
                ),
              ),
              darkTheme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFFF43F5E),
                  brightness: Brightness.dark,
                ),
                useMaterial3: true,
                textTheme: const TextTheme(
                  displayLarge: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  bodyLarge: TextStyle(color: Colors.white70),
                  bodyMedium: TextStyle(color: Colors.white60),
                ),
              ),
              themeMode: currentMode,
              initialRoute: '/splash',
              builder: (context, child) {
                return AnnotatedRegion<SystemUiOverlayStyle>(
                  value: SystemUiOverlayStyle(
                    statusBarColor: Colors.transparent,
                    statusBarIconBrightness: currentMode == ThemeMode.dark
                        ? Brightness.light
                        : Brightness.dark,
                    statusBarBrightness: currentMode == ThemeMode.dark
                        ? Brightness.dark
                        : Brightness.light,
                  ),
                  child: child!,
                );
              },
              routes: {
                '/splash': (context) => const SplashScreen(),
                '/onboarding': (context) => const OnboardingScreen(),
                '/login': (context) => const LoginScreen(),
                '/register': (context) => const RegisterScreen(),
                '/home': (context) => const MainLayout(),
                '/products': (context) => const MainLayout(),
                '/cart': (context) => const MainLayout(),
                '/profile': (context) => const MainLayout(),
                '/edit-profile': (context) => const EditProfileScreen(),
                '/reviews': (context) => const ReviewsScreen(),
                '/order-detail': (context) => const OrderDetailScreen(),
                '/notifications': (context) => const NotificationsScreen(),
                '/checkout': (context) => const CheckoutScreen(),
                '/order-success': (context) => const OrderSuccessScreen(),
              },
            ),
          );
        },
      ),
    );
  }
}
