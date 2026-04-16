/// Contact information item
class ContactInfo {
  const ContactInfo({
    required this.id,
    required this.emoji,
    required this.lineText,
    this.mobileNo,
    this.mail,
  });

  final String id;
  final String emoji;
  final String lineText;
  final String? mobileNo;
  final String? mail;
}

/// Contact Us entity
class ContactUs {
  const ContactUs({
    required this.id,
    required this.phoneCall,
    required this.email,
    required this.chatWhatsapp,
    required this.status,
    required this.contactUsId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final List<ContactInfo> phoneCall;
  final List<ContactInfo> email;
  final List<ContactInfo> chatWhatsapp;
  final bool status;
  final int contactUsId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}

