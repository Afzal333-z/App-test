import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/service_request_model.dart';

class StorageService {
  static const String _userKey = 'current_user';
  static const String _requestsKey = 'service_requests';

  Future<void> saveCurrentUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<User?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  Future<void> clearCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  Future<void> saveServiceRequest(ServiceRequest request) async {
    final prefs = await SharedPreferences.getInstance();
    final requests = await getServiceRequests();
    requests.add(request);
    final requestsJson = requests.map((r) => r.toJson()).toList();
    await prefs.setString(_requestsKey, jsonEncode(requestsJson));
  }

  Future<void> updateServiceRequest(ServiceRequest request) async {
    final prefs = await SharedPreferences.getInstance();
    final requests = await getServiceRequests();
    final index = requests.indexWhere((r) => r.id == request.id);
    if (index != -1) {
      requests[index] = request;
      final requestsJson = requests.map((r) => r.toJson()).toList();
      await prefs.setString(_requestsKey, jsonEncode(requestsJson));
    }
  }

  Future<List<ServiceRequest>> getServiceRequests() async {
    final prefs = await SharedPreferences.getInstance();
    final requestsJson = prefs.getString(_requestsKey);
    if (requestsJson != null) {
      final List<dynamic> decoded = jsonDecode(requestsJson);
      return decoded.map((json) => ServiceRequest.fromJson(json)).toList();
    }
    return [];
  }
}

