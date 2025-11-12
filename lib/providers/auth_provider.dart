import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  final StorageService _storageService = StorageService();
  String? _errorMessage;

  User? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      _currentUser = await _storageService.getCurrentUser();
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load user: ${e.toString()}';
      if (kDebugMode) {
        print('Error loading user: $e');
      }
    }
  }

  Future<bool> login(String email, String password, UserRole role) async {
    try {
      // Simple authentication - in production, use Firebase or backend API
      // For demo purposes, we'll use hardcoded credentials
      final users = _getDemoUsers();
      final user = users.firstWhere(
        (u) => u.email == email && u.role == role,
        orElse: () => User(
          id: '',
          email: '',
          name: '',
          role: role,
        ),
      );

      if (user.id.isNotEmpty) {
        _currentUser = user;
        await _storageService.saveCurrentUser(user);
        _errorMessage = null;
        notifyListeners();
        return true;
      }
      _errorMessage = 'Invalid email or role';
      return false;
    } catch (e) {
      _errorMessage = 'Login failed: ${e.toString()}';
      if (kDebugMode) {
        print('Error during login: $e');
      }
      return false;
    }
  }

  Future<void> logout() async {
    try {
      _currentUser = null;
      await _storageService.clearCurrentUser();
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Logout failed: ${e.toString()}';
      if (kDebugMode) {
        print('Error during logout: $e');
      }
    }
  }

  List<User> _getDemoUsers() {
    return [
      User(
        id: '1',
        email: 'customer@test.com',
        name: 'John Customer',
        role: UserRole.customer,
        phone: '1234567890',
      ),
      User(
        id: '2',
        email: 'admin@test.com',
        name: 'Admin User',
        role: UserRole.admin,
      ),
      User(
        id: '3',
        email: 'servicemen@test.com',
        name: 'Mike Servicemen',
        role: UserRole.servicemen,
        phone: '9876543210',
      ),
    ];
  }
}

