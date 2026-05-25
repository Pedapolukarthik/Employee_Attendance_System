import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import '../models/employee.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final FirestoreService _firestoreService = FirestoreService();

  Employee? _currentEmployee;
  bool _isLoading = false;
  String? _errorMessage;
  bool _initialized = false;

  Employee? get currentEmployee => _currentEmployee;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _authService.currentUser != null;
  bool get isAdmin => _currentEmployee?.role == 'admin';
  bool get isInitialized => _initialized;

  AuthProvider() {
    _init();
  }

  // Initialize and check current user
  Future<void> _init() async {
    _authService.authStateChanges.listen((fb_auth.User? fbUser) async {
      if (fbUser != null) {
        await _fetchEmployeeData(fbUser.uid);
      } else {
        _currentEmployee = null;
      }
      _initialized = true;
      notifyListeners();
    });
  }

  // Force reload current employee details
  Future<void> refreshEmployee() async {
    final uid = _authService.currentUser?.uid;
    if (uid != null) {
      await _fetchEmployeeData(uid);
      notifyListeners();
    }
  }

  // Private helper to fetch and assign employee profile
  Future<void> _fetchEmployeeData(String uid) async {
    try {
      Employee? emp = await _firestoreService.getEmployee(uid);
      if (emp != null) {
        _currentEmployee = emp;
      } else {
        // Fallback: If user exists in Auth but not in Firestore yet,
        // create a skeletal profile using their email.
        final fbUser = _authService.currentUser;
        if (fbUser != null) {
          _currentEmployee = Employee(
            employeeId: uid,
            name: fbUser.displayName ?? 'New Employee',
            email: fbUser.email ?? '',
            department: 'Not Assigned',
            role: 'employee',
            createdAt: DateTime.now(),
          );
          await _firestoreService.saveEmployee(_currentEmployee!);
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  // Register Employee
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String department,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // 1. Create auth user
      fb_auth.UserCredential credential =
          await _authService.registerWithEmailAndPassword(email, password);

      // 2. Create Employee profile model
      String uid = credential.user!.uid;
      Employee newEmployee = Employee(
        employeeId: uid,
        name: name,
        email: email.trim(),
        department: department,
        role: 'employee', // default role
        createdAt: DateTime.now(),
      );

      // 3. Save profile to Firestore
      await _firestoreService.saveEmployee(newEmployee);
      _currentEmployee = newEmployee;

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Login (Employee/Admin)
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      fb_auth.UserCredential credential =
          await _authService.signInWithEmailAndPassword(email, password);
      
      // Fetch user profile
      await _fetchEmployeeData(credential.user!.uid);
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Edit employee profile details
  Future<bool> updateProfile({required String name, required String department}) async {
    if (_currentEmployee == null) return false;
    _setLoading(true);
    _clearError();

    try {
      Employee updated = _currentEmployee!.copyWith(
        name: name,
        department: department,
      );
      await _firestoreService.saveEmployee(updated);
      _currentEmployee = updated;
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Reset Password
  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    _clearError();
    try {
      await _authService.sendPasswordResetEmail(email);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    await _authService.signOut();
    _currentEmployee = null;
    _isLoading = false;
    notifyListeners();
  }

  // Helpers
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
