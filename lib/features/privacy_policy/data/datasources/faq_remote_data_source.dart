import '../models/faq_model.dart';

/// Remote data source interface for FAQ
abstract class FaqRemoteDataSource {
  Future<List<FaqModel>> getFaqs({
    int page = 1,
    int limit = 10,
  });
}

