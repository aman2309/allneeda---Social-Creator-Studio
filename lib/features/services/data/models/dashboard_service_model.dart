import '../../domain/entities/dashboard_service.dart';

/// Model for dashboard service, extends domain entity
class DashboardServiceModel extends DashboardService {
  const DashboardServiceModel({
    required super.id,
    required super.name,
    super.description,
    super.emozji,
    super.status,
    super.serviceId,
  });

  factory DashboardServiceModel.fromJson(Map<String, dynamic> json) {
    return DashboardServiceModel(
      id: json['_id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
      emozji: json['emozji'] as String?,
      status: json['status'] as bool?,
      serviceId: json['service_id'] is int
          ? json['service_id'] as int
          : int.tryParse(json['service_id']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'description': description,
      'emozji': emozji,
      'status': status,
      'service_id': serviceId,
    };
  }
}


