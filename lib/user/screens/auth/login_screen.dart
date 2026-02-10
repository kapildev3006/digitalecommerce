import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/notification_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Logic removed since we only support Google Sign-In now

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF4CA1AF), // Light Blue/Green
                  Color(0xFFC4E0E5), // Lighter Blue
                  Color(0xFFA1FFCE), // Mint
                  // Vibrant Blue-Purple-Pink mix
                  Color(0xFF4F46E5), // Indigo
                  Color(0xFF9333EA), // Purple
                  Color(0xFFDB2777), // Pink
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),

          // Blur/Mesh effect overlay
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              backgroundBlendMode: BlendMode.overlay,
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Glassmorphism Card
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical:
                            60, // Increased vertical padding for better spacing
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Logo/Icon Gradient
                          Container(
                            width: 100, // Slightly larger
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF6366F1), // Indigo
                                  Color(0xFFF43F5E), // Rose
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF6366F1,
                                  ).withValues(alpha: 0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.rocket_launch_rounded,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Digital Store Title
                          const Column(
                            children: [
                              Text(
                                'Digital Store',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Welcome back!',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Sign in to continue',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 48),

                          // Google Sign-In Button (Prominent)
                          Consumer<AuthProvider>(
                            builder: (context, auth, _) {
                              return GestureDetector(
                                onTap: () async {
                                  final authProvider =
                                      Provider.of<AuthProvider>(
                                        context,
                                        listen: false,
                                      );
                                  try {
                                    final args =
                                        ModalRoute.of(
                                              context,
                                            )?.settings.arguments
                                            as Map<String, dynamic>?;
                                    final returnResult =
                                        args?['returnResult'] ?? false;

                                    final success = await authProvider
                                        .signInWithGoogle();

                                    if (success && context.mounted) {
                                      if (returnResult) {
                                        Navigator.of(context).pop(true);
                                      } else {
                                        final navProvider =
                                            Provider.of<NavigationProvider>(
                                              context,
                                              listen: false,
                                            );
                                        final notifProvider =
                                            Provider.of<NotificationProvider>(
                                              context,
                                              listen: false,
                                            );

                                        navProvider.setTab(0);
                                        notifProvider.loadNotifications();
                                        Navigator.of(
                                          context,
                                        ).pushReplacementNamed('/home');
                                      }
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Google Sign-In Error: ${e.toString()}',
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                },
                                child: Container(
                                  width: double.infinity,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.1,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const FaIcon(
                                        FontAwesomeIcons.google,
                                        color: Color(0xFFDB4437),
                                        size: 24,
                                      ),
                                      const SizedBox(width: 16),
                                      if (auth.isLoading)
                                        const SizedBox(
                                          height: 24,
                                          width: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      else
                                        const Text(
                                          'Continue with Google',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF334155),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
