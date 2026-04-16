import 'package:equatable/equatable.dart';

class ArObjectModel extends Equatable {
  const ArObjectModel({
    required this.id,
    required this.arCategorysId,
    required this.image,
    required this.thumbnailUrl,
    required this.target,
    required this.minDeviceRequirements,
    required this.version,
    required this.type,
    required this.sizeMb,
    required this.name,
    required this.description,
    required this.status,
    required this.createdBy,
    required this.updatedBy,
    required this.createdAt,
    required this.updatedAt,
    required this.arId,
  });

  factory ArObjectModel.fromJson(Map<String, dynamic> json) {
    return ArObjectModel(
      id: json['_id'] as String,
      arCategorysId: ArObjectCategory.fromJson(
        json['ar_Categorys_id'] as Map<String, dynamic>,
      ),
      image: json['image'] as String,
      thumbnailUrl: json['thumbnail_url'] as String? ?? '',
      target: json['target'] as String? ?? '',
      minDeviceRequirements: json['min_device_requirements'] as String? ?? '',
      version: json['version'] as String? ?? '',
      type: json['type'] as String? ?? '',
      sizeMb: (json['size_mb'] as num).toInt(),
      name: json['name'] as String,
      description: json['Description'] as String,
      status: json['Status'] as bool,
      createdBy: ArObjectCreatedBy.fromJson(
        json['created_by'] as Map<String, dynamic>,
      ),
      updatedBy: json['updated_by'],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      arId: json['ar_id'] as int,
    );
  }

  final String id;
  final ArObjectCategory arCategorysId;
  final String image;
  final String thumbnailUrl;
  final String target;
  final String minDeviceRequirements;
  final String version;
  final String type;
  final int sizeMb;
  final String name;
  final String description;
  final bool status;
  final ArObjectCreatedBy createdBy;
  final dynamic updatedBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int arId;

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'ar_Categorys_id': arCategorysId.toJson(),
      'image': image,
      'thumbnail_url': thumbnailUrl,
      'target': target,
      'min_device_requirements': minDeviceRequirements,
      'version': version,
      'type': type,
      'size_mb': sizeMb,
      'name': name,
      'Description': description,
      'Status': status,
      'created_by': createdBy.toJson(),
      'updated_by': updatedBy,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'ar_id': arId,
    };
  }

  @override
  List<Object?> get props => [
    id,
    arCategorysId,
    image,
    thumbnailUrl,
    target,
    minDeviceRequirements,
    version,
    type,
    sizeMb,
    name,
    description,
    status,
    createdBy,
    updatedBy,
    createdAt,
    updatedAt,
    arId,
  ];
}

class ArObjectCategory extends Equatable {
  const ArObjectCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.arCategorysId,
  });

  factory ArObjectCategory.fromJson(Map<String, dynamic> json) {
    return ArObjectCategory(
      id: json['_id'] as String,
      name: json['name'] as String,
      description: json['Description'] as String,
      arCategorysId: json['ar_Categorys_id'] as int,
    );
  }

  final String id;
  final String name;
  final String description;
  final int arCategorysId;

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'Description': description,
      'ar_Categorys_id': arCategorysId,
    };
  }

  @override
  List<Object?> get props => [id, name, description, arCategorysId];
}

class ArObjectCreatedBy extends Equatable {
  const ArObjectCreatedBy({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNo,
    required this.userId,
    required this.email,
  });

  factory ArObjectCreatedBy.fromJson(Map<String, dynamic> json) {
    return ArObjectCreatedBy(
      id: json['_id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      phoneNo: json['phoneNo'] as String,
      userId: json['user_id'] as int,
      email: json['Email'] as String,
    );
  }

  final String id;
  final String firstName;
  final String lastName;
  final String phoneNo;
  final int userId;
  final String email;

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firstName': firstName,
      'lastName': lastName,
      'phoneNo': phoneNo,
      'user_id': userId,
      'Email': email,
    };
  }

  @override
  List<Object?> get props => [id, firstName, lastName, phoneNo, userId, email];
}
