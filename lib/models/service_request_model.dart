enum ApplianceType {
  tv,
  washingMachine,
  fridge,
  ac,
  otherElectrical,
}

enum RequestStatus {
  pending,
  assigned,
  inProgress,
  completed,
}

class ServiceRequest {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final ApplianceType applianceType;
  final String address;
  final DateTime createdAt;
  final RequestStatus status;
  final String? assignedServicemenId;
  final String? assignedServicemenName;

  ServiceRequest({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.applianceType,
    required this.address,
    required this.createdAt,
    this.status = RequestStatus.pending,
    this.assignedServicemenId,
    this.assignedServicemenName,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'applianceType': applianceType.toString().split('.').last,
      'address': address,
      'createdAt': createdAt.toIso8601String(),
      'status': status.toString().split('.').last,
      'assignedServicemenId': assignedServicemenId,
      'assignedServicemenName': assignedServicemenName,
    };
  }

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    return ServiceRequest(
      id: json['id'],
      customerId: json['customerId'],
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      applianceType: ApplianceType.values.firstWhere(
        (e) => e.toString().split('.').last == json['applianceType'],
      ),
      address: json['address'],
      createdAt: DateTime.parse(json['createdAt']),
      status: RequestStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
      ),
      assignedServicemenId: json['assignedServicemenId'],
      assignedServicemenName: json['assignedServicemenName'],
    );
  }

  ServiceRequest copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? customerPhone,
    ApplianceType? applianceType,
    String? address,
    DateTime? createdAt,
    RequestStatus? status,
    String? assignedServicemenId,
    String? assignedServicemenName,
  }) {
    return ServiceRequest(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      applianceType: applianceType ?? this.applianceType,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      assignedServicemenId: assignedServicemenId ?? this.assignedServicemenId,
      assignedServicemenName: assignedServicemenName ?? this.assignedServicemenName,
    );
  }
}

