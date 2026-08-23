/// Business document entity
class BusinessDocument {
  const BusinessDocument({required this.name, required this.image});

  final String name;
  final String image;
}

/// Influencer application entity
class InfluencerApplication {
  const InfluencerApplication({
    required this.userId,
    required this.idVerificationType,
    required this.verificationIdImage,
    required this.taxInformationType,
    required this.taxImage,
    required this.bankId,
    required this.businessDocuments,
    required this.emozi,
    required this.status,
  });

  final int userId;
  final String idVerificationType;
  final String verificationIdImage;
  final String taxInformationType;
  final String taxImage;
  final int bankId;
  final List<BusinessDocument> businessDocuments;
  final String emozi;
  final bool status;
}

/// Influencer application response entity
class InfluencerApplicationResponse {
  const InfluencerApplicationResponse({
    required this.success,
    this.message,
    this.data,
  });

  final bool success;
  final String? message;
  final Map<String, dynamic>? data;
}
