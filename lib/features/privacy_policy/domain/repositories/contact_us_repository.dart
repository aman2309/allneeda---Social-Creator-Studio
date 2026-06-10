import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/contact_us.dart';

/// Repository interface for Contact Us
abstract class ContactUsRepository {
  Future<Either<Failure, List<ContactUs>>> getContactUs({
    int page = 1,
    int limit = 10,
  });
}

