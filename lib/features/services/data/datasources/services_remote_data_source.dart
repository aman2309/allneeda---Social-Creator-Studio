import '../models/dashboard_service_model.dart';

/// Remote data source interface for dashboard services
abstract class ServicesRemoteDataSource {
  Future<List<DashboardServiceModel>> getServices();
}


