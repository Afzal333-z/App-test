import 'package:flutter/foundation.dart';
import '../models/service_request_model.dart';
import '../services/storage_service.dart';

class ServiceProvider with ChangeNotifier {
  final List<ServiceRequest> _requests = [];
  final StorageService _storageService = StorageService();

  List<ServiceRequest> get requests => List.unmodifiable(_requests);

  List<ServiceRequest> get pendingRequests =>
      _requests.where((r) => r.status == RequestStatus.pending).toList();

  ServiceProvider() {
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    _requests.addAll(await _storageService.getServiceRequests());
    notifyListeners();
  }

  Future<void> createRequest({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required ApplianceType applianceType,
    required String address,
  }) async {
    final request = ServiceRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      applianceType: applianceType,
      address: address,
      createdAt: DateTime.now(),
      status: RequestStatus.pending,
    );

    _requests.add(request);
    await _storageService.saveServiceRequest(request);
    notifyListeners();
  }

  Future<void> assignServicemen(
    String requestId,
    String servicemenId,
    String servicemenName,
  ) async {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index != -1) {
      _requests[index] = _requests[index].copyWith(
        status: RequestStatus.assigned,
        assignedServicemenId: servicemenId,
        assignedServicemenName: servicemenName,
      );
      await _storageService.updateServiceRequest(_requests[index]);
      notifyListeners();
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
}

