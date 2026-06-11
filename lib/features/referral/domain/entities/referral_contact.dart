import 'package:equatable/equatable.dart';

class ReferralContact extends Equatable {
  const ReferralContact({
    required this.id,
    required this.userId,
    required this.name,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.phoneNo,
    required this.countryCode,
    required this.image,
    required this.isSelected,
  });

  final String id;
  final int userId;
  final String name;
  final String firstName;
  final String lastName;
  final String username;
  final String phoneNo;
  final String countryCode;
  final String image;
  final bool isSelected;

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        firstName,
        lastName,
        username,
        phoneNo,
        countryCode,
        image,
        isSelected,
      ];
}
