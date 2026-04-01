import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AuthProvider({AuthService? authService})
    : _authService = authService ?? AuthService() {
    _authService.authStateChanges().listen((User? user) {
      _user = user;
      if (user != null) {
        _fetchUserRolesAndData();
      } else {
        _user = null;
        _userData = null;
        _isAdmin = false;
      }
      notifyListeners();
    });
  }

  User? _user;
  Map<String, dynamic>? _userData;
  bool _isAdmin = false;

  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  Map<String, dynamic>? get userData => _userData;
  bool get isAdmin => _isAdmin;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  bool get isGuest => _user != null && _user!.isAnonymous;

  // Initialize Auth State (Check current user on startup)
  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = _authService.getCurrentUser();
      if (_user != null) {
        await _fetchUserRolesAndData();
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchUserRolesAndData() async {
    try {
      _isAdmin = await _authService.isAdmin();
      _userData = await _authService.getUserData();
    } catch (e) {
      debugPrint('Error fetching user roles: $e');
    }
  }

  Future<void> refreshUserData() async {
    await _fetchUserRolesAndData();
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signIn(email: email, password: password);
      _user = _authService.getCurrentUser();
      await _fetchUserRolesAndData();
    } catch (e) {
      if (e is FirebaseAuthException) {
        _errorMessage = e.message;
      } else {
        _errorMessage = e.toString();
      }
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInWithGoogle() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userCredential = await _authService.signInWithGoogle();
      if (userCredential != null) {
        _user = _authService.getCurrentUser();
        await _fetchUserRolesAndData();
      }
    } catch (e) {
      if (e is FirebaseAuthException) {
        _errorMessage = e.message;
      } else {
        _errorMessage = e.toString();
      }
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInWithApple() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userCredential = await _authService.signInWithApple();
      if (userCredential != null) {
        _user = _authService.getCurrentUser();
        await _fetchUserRolesAndData();
      }
    } catch (e) {
      if (e is FirebaseAuthException) {
        _errorMessage = e.message;
      } else {
        _errorMessage = e.toString();
      }
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInAnonymously() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final userCredential = await _authService.signInAnonymously();
      if (userCredential != null) {
        _user = _authService.getCurrentUser();
        await _fetchUserRolesAndData();
      }
    } catch (e) {
      if (e is FirebaseAuthException) {
        _errorMessage = e.message;
      } else {
        _errorMessage = e.toString();
      }
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.signUp(
        email: email,
        password: password,
        name: name,
      );
      _user = _authService.getCurrentUser();
      await _fetchUserRolesAndData();
    } catch (e) {
      if (e is FirebaseAuthException) {
        _errorMessage = e.message;
      } else {
        _errorMessage = e.toString();
      }
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteAccount() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.deleteAccount();
      _user = null;
      _userData = null;
      _isAdmin = false;
    } catch (e) {
      if (e is FirebaseAuthException) {
        _errorMessage = e.message;
      } else {
        _errorMessage = e.toString();
      }
      rethrow;
    } finally {
      if (hasListeners) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.signOut();
      _user = null;
      _userData = null;
      _isAdmin = false;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
