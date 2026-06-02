import '../models/about_app_model.dart';

/// Remote data source interface for About App
abstract class AboutAppRemoteDataSource {
  Future<List<AboutAppModel>> getAboutApps({
    int page = 1,
    int limit = 10,
  });
}

