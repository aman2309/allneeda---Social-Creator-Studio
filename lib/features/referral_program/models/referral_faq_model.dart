class ReferralFaqResponse {
  final bool success;
  final String message;
  final ReferralFaqData data;
  final DateTime? timestamp;

  const ReferralFaqResponse({
    required this.success,
    required this.message,
    required this.data,
    this.timestamp,
  });

  factory ReferralFaqResponse.fromJson(Map<String, dynamic> json) {
    return ReferralFaqResponse(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: ReferralFaqData.fromJson(
        json['data'] is Map
            ? Map<String, dynamic>.from(json['data'] as Map)
            : <String, dynamic>{},
      ),
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? ''),
    );
  }
}

class ReferralFaqData {
  final String title;
  final List<ReferralFaqItem> items;

  const ReferralFaqData({required this.title, required this.items});

  factory ReferralFaqData.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];

    final List<ReferralFaqItem> items = [];

    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          items.add(ReferralFaqItem.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return ReferralFaqData(
      title: json['title']?.toString() ?? 'Referral FAQ',
      items: items,
    );
  }
}

class ReferralFaqItem {
  final String id;
  final int faqId;
  final String question;
  final String answer;

  const ReferralFaqItem({
    required this.id,
    required this.faqId,
    required this.question,
    required this.answer,
  });

  factory ReferralFaqItem.fromJson(Map<String, dynamic> json) {
    return ReferralFaqItem(
      id: json['_id']?.toString() ?? '',
      faqId: _parseInt(json['Faq_id']),
      question: json['question']?.toString() ?? '',
      answer: json['answer']?.toString() ?? '',
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
