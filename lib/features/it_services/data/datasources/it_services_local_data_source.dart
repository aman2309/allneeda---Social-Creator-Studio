import '../models/it_service_model.dart';

/// Local data source interface for IT services
abstract class ItServicesLocalDataSource {
  Future<List<ItServiceModel>> getCachedItServices();
  Future<void> cacheItServices(List<ItServiceModel> services);
  Future<void> clearCache();
}

