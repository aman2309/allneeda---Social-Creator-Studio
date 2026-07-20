import 'package:mr_amani_customer_app/features/user_profile/data/datasources/user_profile_remote_data_source.dart';
//
// class DeleteUser {
//   final UserProfileRemoteDataSource remoteDataSource;
//
//   DeleteUser(this.remoteDataSource);
//
//   Future<void> call(int userId) async {
//     await remoteDataSource.deleteUser(userId);
//   }
// }

class DeleteUser {
  final UserProfileRemoteDataSource remoteDataSource;

  DeleteUser(this.remoteDataSource);

  Future<void> call(String userId) async {
    // ✅ CHANGE int → String
    await remoteDataSource.deleteUser(userId);
  }
}
