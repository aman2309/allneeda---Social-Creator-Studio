import '../models/contact_us_model.dart';

/// Remote data source interface for Contact Us
abstract class ContactUsRemoteDataSource {
  Future<List<ContactUsModel>> getContactUs({
    int page = 1,
    int limit = 10,
  });
}

