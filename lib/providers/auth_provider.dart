import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  final StorageService _storageService = StorageService();

  User? get currentUser => _currentUser;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    _currentUser = await _storageService.getCurrentUser();
    notifyListeners();
  }

  Future<bool> login(String email, String password, UserRole role) async {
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
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _currentUser = null;
    await _storageService.clearCurrentUser();
    notifyListeners();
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

