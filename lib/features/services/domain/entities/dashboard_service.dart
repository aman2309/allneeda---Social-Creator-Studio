/// Dashboard service entity for top-level services on the home dashboard
class DashboardService {
  const DashboardService({
    required this.id,
    required this.name,
    this.description,
    this.emozji,
    this.status,
    this.serviceId,
  });

  final String id;
  final String name;
  final String? description;
  final String? emozji;
  final bool? status;
  final int? serviceId;
}


