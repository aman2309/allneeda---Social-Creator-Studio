import '../../domain/entities/influencer_application.dart';

/// Business document model
class BusinessDocumentModel extends BusinessDocument {
  const BusinessDocumentModel({required super.name, required super.image});

  factory BusinessDocumentModel.fromJson(Map<String, dynamic> json) {
    return BusinessDocumentModel(
      name: json['name'] as String,
      image: json['image'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'image': image};
  }
}

/// Influencer application model
class InfluencerApplicationModel extends InfluencerApplication {
  const InfluencerApplicationModel({
    required super.userId,
    required super.idVerificationType,
    required super.verificationIdImage,
    required super.taxInformationType,
    required super.taxImage,
    required super.bankId,
    required super.businessDocuments,
    required super.emozi,
    required super.status,
  });

  factory InfluencerApplicationModel.fromJson(Map<String, dynamic> json) {
    return InfluencerApplicationModel(
      userId: json['User_id'] as int,
      idVerificationType: json['IdVerfication_type'] as String,
      verificationIdImage: json['VerificationId_Image'] as String,
      taxInformationType: json['TaxInformationType'] as String,
      taxImage: json['Tax_Image'] as String,
      bankId: json['Bank_id'] as int,
      businessDocuments:
          (json['BusinessDcouments'] as List<dynamic>?)
              ?.map(
                (doc) =>
                    BusinessDocumentModel.fromJson(doc as Map<String, dynamic>),
              )
              .toList() ??
          [],
      emozi: json['emozi'] as String? ?? '😊',
      status: json['Status'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'User_id': userId,
      'IdVerfication_type': idVerificationType,
      'VerificationId_Image': verificationIdImage,
      'TaxInformationType': taxInformationType,
      'Tax_Image': taxImage,
      'Bank_id': bankId,
      'BusinessDcouments': businessDocuments
          .map(
            (doc) => BusinessDocumentModel(
              name: doc.name,
              image: doc.image,
            ).toJson(),
          )
          .toList(),
      'emozi': emozi,
      'Status': status,
    };
  }
}

/// Influencer application response model
class InfluencerApplicationResponseModel extends InfluencerApplicationResponse {
  const InfluencerApplicationResponseModel({
    required super.success,
    super.message,
    super.data,
  });

  factory InfluencerApplicationResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return InfluencerApplicationResponseModel(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: json['data'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      if (message != null) 'message': message,
      if (data != null) 'data': data,
    };
  }
}
