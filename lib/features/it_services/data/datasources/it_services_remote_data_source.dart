import '../models/it_service_model.dart';

/// Remote data source interface for IT services
abstract class ItServicesRemoteDataSource {
  Future<List<ItServiceModel>> getItServices();
  Future<ItServiceModel> getItServiceById(String id);
  Future<List<ItServiceModel>> getItServicesByCategory(String category);
}

