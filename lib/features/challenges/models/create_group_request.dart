class CreateGroupRequest {
  final String name;
  final String coverImage;

  CreateGroupRequest({
    required this.name,
    required this.coverImage,
  });

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "coverImage": coverImage,
    };
  }
}