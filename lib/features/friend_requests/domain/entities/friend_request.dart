import 'package:equatable/equatable.dart';
import '../../../../features/user_profile/domain/entities/user_profile.dart';

/// Friend request entity
class FriendRequest extends Equatable {
  const FriendRequest({
    required this.id,
    required this.sender,
    required this.receiver,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final UserProfile sender;
  final UserProfile receiver;
  final String status; // 'pending', 'accepted', 'rejected'
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
        id,
        sender,
        receiver,
        status,
        createdAt,
        updatedAt,
      ];
}
