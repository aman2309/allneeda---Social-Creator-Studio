import '../../domain/entities/about_app.dart';

/// Branch data model
class BranchModel extends Branch {
  const BranchModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.address,
    required super.businessBranchId,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      address: json['Address'] as String? ?? json['address'] as String? ?? '',
      businessBranchId:
          json['business_Branch_id'] as int? ??
          json['businessBranchId'] as int? ??
          0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'Address': address,
      'business_Branch_id': businessBranchId,
    };
  }
}

/// User data model
class UserModel extends User {
  const UserModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    super.phoneNo,
    super.userId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      phoneNo: json['phoneNo'] as String?,
      userId: json['user_id'] as int? ?? json['userId'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      if (phoneNo != null) 'phoneNo': phoneNo,
      if (userId != null) 'user_id': userId,
    };
  }
}

/// About App data model
class AboutAppModel extends AboutApp {
  const AboutAppModel({
    required super.id,
    required super.branchId,
    required super.logo,
    required super.aboutUs,
    required super.status,
    required super.aboutAppId,
    super.createdBy,
    super.updatedBy,
    super.createdAt,
    super.updatedAt,
  });

  factory AboutAppModel.fromJson(Map<String, dynamic> json) {
    return AboutAppModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      branchId: json['Branch_Id'] != null
          ? BranchModel.fromJson(json['Branch_Id'] as Map<String, dynamic>)
          : const BranchModel(
              id: '',
              firstName: '',
              lastName: '',
              address: '',
              businessBranchId: 0,
            ),
      logo: json['logo'] as String? ?? '',
      aboutUs: json['aboutus'] as String? ?? json['aboutUs'] as String? ?? '',
      status: json['Status'] as bool? ?? json['status'] as bool? ?? false,
      aboutAppId:
          json['Help_Support_AboutApp_id'] as int? ??
          json['aboutAppId'] as int? ??
          0,
      createdBy: json['created_by'] != null
          ? UserModel.fromJson(json['created_by'] as Map<String, dynamic>)
          : null,
      updatedBy: json['updated_by'] != null
          ? UserModel.fromJson(json['updated_by'] as Map<String, dynamic>)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'Branch_Id': (branchId as BranchModel).toJson(),
      'logo': logo,
      'aboutus': aboutUs,
      'Status': status,
      'Help_Support_AboutApp_id': aboutAppId,
      if (createdBy != null) 'created_by': (createdBy as UserModel).toJson(),
      if (updatedBy != null) 'updated_by': (updatedBy as UserModel).toJson(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
