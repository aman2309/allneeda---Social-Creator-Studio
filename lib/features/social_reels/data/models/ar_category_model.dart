import 'package:equatable/equatable.dart';

class ArCategoryModel extends Equatable {
  const ArCategoryModel({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.createdBy,
    required this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.arCategorysId,
  });

  factory ArCategoryModel.fromJson(Map<String, dynamic> json) {
    return ArCategoryModel(
      id: json['_id'] as String,
      name: json['name'] as String,
      description: json['Description'] as String,
      status: json['Status'] as bool,
      createdBy: ArCategoryCreatedBy.fromJson(
        json['created_by'] as Map<String, dynamic>,
      ),
      updatedBy: json['updated_by'],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      arCategorysId: json['ar_Categorys_id'] as int,
    );
  }

  final String id;
  final String name;
  final String description;
  final bool status;
  final ArCategoryCreatedBy createdBy;
  final dynamic updatedBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int arCategorysId;

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'Description': description,
      'Status': status,
      'created_by': createdBy.toJson(),
      'updated_by': updatedBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'ar_Categorys_id': arCategorysId,
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    status,
    createdBy,
    updatedBy,
    createdAt,
    updatedAt,
    arCategorysId,
  ];
}

class ArCategoryCreatedBy extends Equatable {
  const ArCategoryCreatedBy({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNo,
    required this.userId,
  });

  factory ArCategoryCreatedBy.fromJson(Map<String, dynamic> json) {
    return ArCategoryCreatedBy(
      id: json['_id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      phoneNo: json['phoneNo'] as String,
      userId: json['user_id'] as int,
    );
  }

  final String id;
  final String firstName;
  final String lastName;
  final String phoneNo;
  final int userId;

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNo': phoneNo,
      'user_id': userId,
    };
  }

  @override
  List<Object?> get props => [id, firstName, lastName, phoneNo, userId];
}
