import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/service_request_model.dart';

class StorageService {
  static const String _userKey = 'current_user';
  static const String _requestsKey = 'service_requests';

  Future<void> saveCurrentUser(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userKey, jsonEncode(user.toJson()));
    } catch (e) {
      if (kDebugMode) {
        print('Error saving user: $e');
      }
      rethrow;
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);
      if (userJson != null) {
        return User.fromJson(jsonDecode(userJson));
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting user: $e');
      }
      return null;
    }
  }

  Future<void> clearCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_userKey);
    } catch (e) {
      if (kDebugMode) {
        print('Error clearing user: $e');
      }
      rethrow;
    }
  }

  Future<void> saveServiceRequest(ServiceRequest request) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final requests = await getServiceRequests();
      requests.add(request);
      final requestsJson = requests.map((r) => r.toJson()).toList();
      await prefs.setString(_requestsKey, jsonEncode(requestsJson));
    } catch (e) {
      if (kDebugMode) {
        print('Error saving service request: $e');
      }
      rethrow;
    }
  }

  Future<void> updateServiceRequest(ServiceRequest request) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final requests = await getServiceRequests();
      final index = requests.indexWhere((r) => r.id == request.id);
      if (index != -1) {
        requests[index] = request;
        final requestsJson = requests.map((r) => r.toJson()).toList();
        await prefs.setString(_requestsKey, jsonEncode(requestsJson));
      } else {
        throw Exception('Request not found');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating service request: $e');
      }
      rethrow;
    }
  }

  Future<List<ServiceRequest>> getServiceRequests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final requestsJson = prefs.getString(_requestsKey);
      if (requestsJson != null) {
        final List<dynamic> decoded = jsonDecode(requestsJson);
        return decoded.map((json) => ServiceRequest.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      if (kDebugMode) {
        print('Error getting service requests: $e');
      }
      return [];
    }
  }
}

