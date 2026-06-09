/// Branch entity
class Branch {
  const Branch({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.address,
    required this.businessBranchId,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String address;
  final int businessBranchId;
}

/// User entity (for created_by and updated_by)
class User {
  const User({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.phoneNo,
    this.userId,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String? phoneNo;
  final int? userId;
}

/// About App entity
class AboutApp {
  const AboutApp({
    required this.id,
    required this.branchId,
    required this.logo,
    required this.aboutUs,
    required this.status,
    required this.aboutAppId,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final Branch branchId;
  final String logo;
  final String aboutUs;
  final bool status;
  final int aboutAppId;
  final User? createdBy;
  final User? updatedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

