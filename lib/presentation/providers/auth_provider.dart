import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final String? currentUserEmail;
  final String? errorMessage;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.currentUserEmail,
    this.errorMessage,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    String? currentUserEmail,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      currentUserEmail: currentUserEmail ?? this.currentUserEmail,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
}

class AuthNotifier extends StateNotifier<AuthState> {
  static const String _usersKey = 'auth_users';
  static const String _currentUserKey = 'auth_current_user';

  AuthNotifier() : super(const AuthState());

  Future<void> restoreSession() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentUserEmail = prefs.getString(_currentUserKey);
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: currentUserEmail != null,
        currentUserEmail: currentUserEmail,
        clearError: true,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        currentUserEmail: null,
        errorMessage: 'Failed to restore session',
      );
    }
  }

  Future<bool> signup({
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final normalizedEmail = _normalizeEmail(email);
      _validateEmail(normalizedEmail);
      _validatePassword(password);
      if (password != confirmPassword) {
        throw const AuthException('Passwords do not match');
      }

      final prefs = await SharedPreferences.getInstance();
      final users = _readUsers(prefs);

      if (users.containsKey(normalizedEmail)) {
        throw const AuthException('User already exists with this email');
      }

      users[normalizedEmail] = password;
      await _saveUsers(prefs, users);

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        currentUserEmail: null,
        clearError: true,
      );
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        currentUserEmail: null,
        errorMessage: e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        currentUserEmail: null,
        errorMessage: 'Signup failed. Please try again.',
      );
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final normalizedEmail = _normalizeEmail(email);
      _validateEmail(normalizedEmail);
      _validatePassword(password);

      final prefs = await SharedPreferences.getInstance();
      final users = _readUsers(prefs);
      final storedPassword = users[normalizedEmail];

      if (storedPassword == null || storedPassword != password) {
        throw const AuthException('Invalid email or password');
      }

      await prefs.setString(_currentUserKey, normalizedEmail);

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        currentUserEmail: normalizedEmail,
        clearError: true,
      );
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        currentUserEmail: null,
        errorMessage: e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        currentUserEmail: null,
        errorMessage: 'Login failed. Please try again.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
    state = state.copyWith(
      isAuthenticated: false,
      currentUserEmail: null,
      clearError: true,
    );
  }

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  void _validateEmail(String email) {
    if (email.isEmpty) {
      throw const AuthException('Email is required');
    }
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) {
      throw const AuthException('Please enter a valid email');
    }
  }

  void _validatePassword(String password) {
    if (password.isEmpty) {
      throw const AuthException('Password is required');
    }
    if (password.length < 6) {
      throw const AuthException('Password must be at least 6 characters');
    }
  }

  Map<String, String> _readUsers(SharedPreferences prefs) {
    final rawUsers = prefs.getString(_usersKey);
    if (rawUsers == null || rawUsers.isEmpty) {
      return {};
    }
    final decoded = jsonDecode(rawUsers);
    if (decoded is! Map<String, dynamic>) {
      return {};
    }
    return decoded.map((key, value) => MapEntry(key, value.toString()));
  }

  Future<void> _saveUsers(SharedPreferences prefs, Map<String, String> users) async {
    await prefs.setString(_usersKey, jsonEncode(users));
  }
}
