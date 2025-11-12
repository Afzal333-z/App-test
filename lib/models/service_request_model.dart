enum ApplianceType {
  washingMachine,
  refrigerator,
  airConditioner,
  microwave,
  dishwasher,
  oven,
}

extension ApplianceTypeExtension on ApplianceType {
  String get name {
    switch (this) {
      case ApplianceType.washingMachine:
        return 'washingMachine';
      case ApplianceType.refrigerator:
        return 'refrigerator';
      case ApplianceType.airConditioner:
        return 'airConditioner';
      case ApplianceType.microwave:
        return 'microwave';
      case ApplianceType.dishwasher:
        return 'dishwasher';
      case ApplianceType.oven:
        return 'oven';
    }
  }

  static ApplianceType fromString(String value) {
    switch (value) {
      case 'washingMachine':
        return ApplianceType.washingMachine;
      case 'refrigerator':
        return ApplianceType.refrigerator;
      case 'airConditioner':
        return ApplianceType.airConditioner;
      case 'microwave':
        return ApplianceType.microwave;
      case 'dishwasher':
        return ApplianceType.dishwasher;
      case 'oven':
        return ApplianceType.oven;
      default:
        throw ArgumentError('Invalid appliance type: $value');
    }
  }
}

enum RequestStatus {
  pending,
  assigned,
  inProgress,
  completed,
  cancelled,
}

extension RequestStatusExtension on RequestStatus {
  String get name {
    switch (this) {
      case RequestStatus.pending:
        return 'pending';
      case RequestStatus.assigned:
        return 'assigned';
      case RequestStatus.inProgress:
        return 'inProgress';
      case RequestStatus.completed:
        return 'completed';
      case RequestStatus.cancelled:
        return 'cancelled';
    }
  }

  static RequestStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return RequestStatus.pending;
      case 'assigned':
        return RequestStatus.assigned;
      case 'inProgress':
        return RequestStatus.inProgress;
      case 'completed':
        return RequestStatus.completed;
      case 'cancelled':
        return RequestStatus.cancelled;
      default:
        throw ArgumentError('Invalid request status: $value');
    }
  }
}

class ServiceRequest {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final ApplianceType applianceType;
  final String address;
  final String description;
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
    required this.description,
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
      'applianceType': applianceType.name,
      'address': address,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'status': status.name,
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
      applianceType: ApplianceTypeExtension.fromString(json['applianceType']),
      address: json['address'],
      description: json['description'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      status: RequestStatusExtension.fromString(json['status']),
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
    String? description,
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
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      assignedServicemenId: assignedServicemenId ?? this.assignedServicemenId,
      assignedServicemenName: assignedServicemenName ?? this.assignedServicemenName,
    );
  }
}

