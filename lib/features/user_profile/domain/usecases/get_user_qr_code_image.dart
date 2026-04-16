import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/user_profile_repository.dart';

/// Use case for getting the authenticated user's QR code image
///
/// Returns a Base64-encoded PNG string that can be decoded and displayed.
class GetUserQrCodeImage {
  GetUserQrCodeImage(this.repository);

  final UserProfileRepository repository;

  Future<Either<Failure, String>> call(int userId) async {
    return repository.getUserQrCodeImage(userId);
  }
}


