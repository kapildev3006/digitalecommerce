import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId:
        "12848595037-shv029i38utmb4frj92e9pjnsoq5bhcp.apps.googleusercontent.com",
    scopes: ['email', 'profile'],
  );

  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? userData = prefs.getString('user_data');
      if (userData != null) {
        _user = UserModel.fromJson(jsonDecode(userData));
        // Ensure token is set if it was saved separately
        final token = prefs.getString('auth_token');
        if (token != null && _user != null) {
          _user = UserModel(
            id: _user!.id,
            name: _user!.name,
            email: _user!.email,
            profileImage: _user!.profileImage,
            token: token,
            phone: _user!.phone,
            address: _user!.address,
          );
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _authService.login(email, password);

      // Save to shared prefs
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(_user!.toJson()));
      await prefs.setString('auth_token', _user!.token ?? '');

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<String?> uploadImage(File imageFile) async {
    return await _authService.uploadImage(imageFile);
  }

  Future<bool> register(
    String name,
    String email,
    String password, {
    String? phone,
    String? avatar,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await _authService.register(
        name,
        email,
        password,
        phone: phone,
        avatar: avatar,
      );

      // Save to shared prefs
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(_user!.toJson()));
      await prefs.setString('auth_token', _user!.token ?? '');

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logout() async {
    await signOutGoogle(); // Sign out from Google if logged in with Google
    await _authService.logout();
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
    await prefs.remove('auth_token');
    notifyListeners();
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? profileImage,
    String? phone,
    String? address,
  }) async {
    if (_user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      String? avatarUrl;
      if (profileImage != null && File(profileImage).existsSync()) {
        avatarUrl = await _authService.uploadImage(File(profileImage));
      }

      _user = await _authService.updateProfile(
        _user!.token!,
        name: name,
        email: email,
        phone: phone,
        address: address,
        avatar: avatarUrl,
      );

      // Save to shared prefs
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(_user!.toJson()));

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> forgotPassword(String email) async {
    await _authService.forgotPassword(email);
  }

  // Google Sign-In Method
  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User canceled the sign-in
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Authenticate with backend
      _user = await _authService.googleLogin(
        name: googleUser.displayName ?? 'User',
        email: googleUser.email,
        googleId: googleUser.id,
        avatar: googleUser.photoUrl,
      );

      // Save to shared prefs
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(_user!.toJson()));
      await prefs.setString('auth_token', _user!.token ?? '');
      await prefs.setBool('google_signin', true);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Error signing in with Google: $e');
      rethrow;
    }
  }

  // Sign out from Google
  Future<void> signOutGoogle() async {
    final prefs = await SharedPreferences.getInstance();
    final isGoogleSignIn = prefs.getBool('google_signin') ?? false;

    if (isGoogleSignIn) {
      await _googleSignIn.signOut();
      await prefs.remove('google_signin');
    }
  }
}
