import 'package:flutter/foundation.dart';
import '../models/service_request_model.dart';
import '../services/storage_service.dart';

class ServiceProvider with ChangeNotifier {
  final List<ServiceRequest> _requests = [];
  final StorageService _storageService = StorageService();
  String? _errorMessage;
  bool _isLoading = false;

  List<ServiceRequest> get requests => List.unmodifiable(_requests);
  String? get errorMessage => _errorMessage;
  bool get isLoading => _isLoading;

  List<ServiceRequest> get pendingRequests =>
      _requests.where((r) => r.status == RequestStatus.pending).toList();

  ServiceProvider() {
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    try {
      _isLoading = true;
      notifyListeners();

      final loadedRequests = await _storageService.getServiceRequests();
      _requests.clear();
      _requests.addAll(loadedRequests);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to load requests: ${e.toString()}';
      if (kDebugMode) {
        print('Error loading requests: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await _loadRequests();
  }

  Future<bool> createRequest({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required ApplianceType applianceType,
    required String address,
    required String description,
  }) async {
    try {
      final request = ServiceRequest(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        customerId: customerId,
        customerName: customerName,
        customerPhone: customerPhone,
        applianceType: applianceType,
        address: address,
        description: description,
        createdAt: DateTime.now(),
        status: RequestStatus.pending,
      );

      _requests.add(request);
      await _storageService.saveServiceRequest(request);
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create request: ${e.toString()}';
      if (kDebugMode) {
        print('Error creating request: $e');
      }
      return false;
    }
  }

  Future<bool> assignServicemen(
    String requestId,
    String servicemenId,
    String servicemenName,
  ) async {
    try {
      final index = _requests.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        _requests[index] = _requests[index].copyWith(
          status: RequestStatus.assigned,
          assignedServicemenId: servicemenId,
          assignedServicemenName: servicemenName,
        );
        await _storageService.updateServiceRequest(_requests[index]);
        _errorMessage = null;
        notifyListeners();
        return true;
      }
      _errorMessage = 'Request not found';
      return false;
    } catch (e) {
      _errorMessage = 'Failed to assign servicemen: ${e.toString()}';
      if (kDebugMode) {
        print('Error assigning servicemen: $e');
      }
      return false;
    }
  }

  Future<bool> updateRequestStatus(
    String requestId,
    RequestStatus newStatus,
  ) async {
    try {
      final index = _requests.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        _requests[index] = _requests[index].copyWith(status: newStatus);
        await _storageService.updateServiceRequest(_requests[index]);
        _errorMessage = null;
        notifyListeners();
        return true;
      }
      _errorMessage = 'Request not found';
      return false;
    } catch (e) {
      _errorMessage = 'Failed to update status: ${e.toString()}';
      if (kDebugMode) {
        print('Error updating status: $e');
      }
      return false;
    }
  }

  List<ServiceRequest> getRequestsForCustomer(String customerId) {
    return _requests.where((r) => r.customerId == customerId).toList();
  }

  List<ServiceRequest> getRequestsForServicemen(String servicemenId) {
    return _requests
        .where((r) => r.assignedServicemenId == servicemenId)
        .toList();
  }

  List<ServiceRequest> searchRequests(String query) {
    if (query.isEmpty) return requests;

    final lowerQuery = query.toLowerCase();
    return _requests.where((r) {
      return r.customerName.toLowerCase().contains(lowerQuery) ||
          r.customerPhone.contains(lowerQuery) ||
          r.address.toLowerCase().contains(lowerQuery) ||
          r.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  List<ServiceRequest> filterByStatus(RequestStatus? status) {
    if (status == null) return requests;
    return _requests.where((r) => r.status == status).toList();
  }

  List<ServiceRequest> filterByAppliance(ApplianceType? type) {
    if (type == null) return requests;
    return _requests.where((r) => r.applianceType == type).toList();
  }
}

