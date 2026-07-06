class LiveViewerResponseModel {
  final bool success;
  final String message;
  final List<LiveViewerModel> data;
  final LiveViewerPagination pagination;

  LiveViewerResponseModel({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
  });

  factory LiveViewerResponseModel.fromJson(Map<String, dynamic> json) {
    return LiveViewerResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => LiveViewerModel.fromJson(e))
          .toList(),
      pagination: LiveViewerPagination.fromJson(
        json['pagination'] ?? {},
      ),
    );
  }
}

class LiveViewerPagination {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;
  final bool hasNextPage;
  final bool hasPrevPage;

  LiveViewerPagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory LiveViewerPagination.fromJson(Map<String, dynamic> json) {
    return LiveViewerPagination(
      currentPage: json['currentPage'] ?? 1,
      totalPages: json['totalPages'] ?? 1,
      totalItems: json['totalItems'] ?? 0,
      itemsPerPage: json['itemsPerPage'] ?? 20,
      hasNextPage: json['hasNextPage'] ?? false,
      hasPrevPage: json['hasPrevPage'] ?? false,
    );
  }
}

class LiveViewerModel {
  final String id;
  final String userId;
  final String status;
  final bool isMuted;
  final DateTime? joinedAt;
  final DateTime? leftAt;
  final LiveViewerUser user;

  LiveViewerModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.isMuted,
    required this.joinedAt,
    required this.leftAt,
    required this.user,
  });

  factory LiveViewerModel.fromJson(Map<String, dynamic> json) {
    return LiveViewerModel(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      status: json['status'] ?? '',
      isMuted: json['isMuted'] ?? false,
      joinedAt: json['joinedAt'] != null
          ? DateTime.tryParse(json['joinedAt'])
          : null,
      leftAt: json['leftAt'] != null
          ? DateTime.tryParse(json['leftAt'])
          : null,
      user: LiveViewerUser.fromJson(json['user'] ?? {}),
    );
  }
}

class LiveViewerUser {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final int userId;

  LiveViewerUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.userId,
  });

  String get fullName =>
      "$firstName ${lastName.trim()}".trim();

  factory LiveViewerUser.fromJson(Map<String, dynamic> json) {
    return LiveViewerUser(
      id: json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['Email'] ?? '',
      userId: json['user_id'] ?? 0,
    );
  }
}