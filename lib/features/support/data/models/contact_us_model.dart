import '../../domain/entities/contact_us.dart';

/// Contact information data model
class ContactInfoModel extends ContactInfo {
  const ContactInfoModel({
    required super.id,
    required super.emoji,
    required super.lineText,
    super.mobileNo,
    super.mail,
  });

  factory ContactInfoModel.fromJson(Map<String, dynamic> json) {
    return ContactInfoModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      emoji: json['Emozi'] as String? ?? json['emoji'] as String? ?? '',
      lineText:
          json['LineText'] as String? ?? json['lineText'] as String? ?? '',
      mobileNo: json['MobileNo'] as String? ?? json['mobileNo'] as String?,
      mail: json['mail'] as String? ?? json['email'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'Emozi': emoji,
      'LineText': lineText,
      if (mobileNo != null) 'MobileNo': mobileNo,
      if (mail != null) 'mail': mail,
    };
  }
}

/// Contact Us data model
class ContactUsModel extends ContactUs {
  const ContactUsModel({
    required super.id,
    required super.phoneCall,
    required super.email,
    required super.chatWhatsapp,
    required super.status,
    required super.contactUsId,
    super.createdAt,
    super.updatedAt,
  });

  factory ContactUsModel.fromJson(Map<String, dynamic> json) {
    return ContactUsModel(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      phoneCall: (json['phoneCall'] as List<dynamic>? ?? [])
          .map(
            (item) => ContactInfoModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      email:
          (json['Email'] as List<dynamic>? ??
                  json['email'] as List<dynamic>? ??
                  [])
              .map(
                (item) =>
                    ContactInfoModel.fromJson(item as Map<String, dynamic>),
              )
              .toList(),
      chatWhatsapp:
          (json['ChatWhatsapp'] as List<dynamic>? ??
                  json['chatWhatsapp'] as List<dynamic>? ??
                  [])
              .map(
                (item) =>
                    ContactInfoModel.fromJson(item as Map<String, dynamic>),
              )
              .toList(),
      status: json['Status'] as bool? ?? json['status'] as bool? ?? false,
      contactUsId:
          json['ContactUs_id'] as int? ?? json['contactUsId'] as int? ?? 0,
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
      'phoneCall': phoneCall
          .map((item) => (item as ContactInfoModel).toJson())
          .toList(),
      'Email': email
          .map((item) => (item as ContactInfoModel).toJson())
          .toList(),
      'ChatWhatsapp': chatWhatsapp
          .map((item) => (item as ContactInfoModel).toJson())
          .toList(),
      'Status': status,
      'ContactUs_id': contactUsId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
