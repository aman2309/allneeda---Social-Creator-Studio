class ReelVoteOption {
  final String id;
  final String text;
  final int voteCount;

  const ReelVoteOption({
    required this.id,
    required this.text,
    required this.voteCount,
  });

  factory ReelVoteOption.fromJson(Map<String, dynamic> json) {
    return ReelVoteOption(
      id: json['_id']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      voteCount: (json['voteCount'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'text': text,
    'voteCount': voteCount,
  };
}

class ReelVsItem {
  final String image;
  final String title;
  final int voteCount;

  const ReelVsItem({
    required this.image,
    required this.title,
    required this.voteCount,
  });

  factory ReelVsItem.fromJson(Map<String, dynamic> json) {
    return ReelVsItem(
      image: json['image']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      voteCount: (json['voteCount'] ?? 0) as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'image': image,
    'title': title,
    'voteCount': voteCount,
  };
}
