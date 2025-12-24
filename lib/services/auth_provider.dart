// lib/auth_provider.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // 🎯 IMPORTANT: Replace this with your actual authentication logic.
  // This value should reflect the state of Firebase/other auth service.
  bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;

  User? _currentUser;

  AuthProvider() {
    // Listen to authentication state changes
    _auth.authStateChanges().listen((User? user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  // Expose the raw Firebase User object
  User? get currentUser => _currentUser;

  // Example functions (you'll implement these fully):
  void login() {
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }
}
