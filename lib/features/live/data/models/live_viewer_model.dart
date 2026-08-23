import '../../domain/entities/live_viewer.dart';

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
      pagination: LiveViewerPagination.fromJson(json['pagination'] ?? {}),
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

class LiveViewerModel extends LiveViewer {
  LiveViewerModel({
    required super.id,
    required super.userId,
    required super.status,
    required super.isMuted,
    super.joinedAt,
    super.leftAt,
    required super.user,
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
      leftAt: json['leftAt'] != null ? DateTime.tryParse(json['leftAt']) : null,
      user: LiveViewerUserModel.fromJson(json['user'] ?? {}),
    );
  }
}

class LiveViewerUserModel extends LiveViewerUser {
  LiveViewerUserModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.userId,
  });

  factory LiveViewerUserModel.fromJson(Map<String, dynamic> json) {
    return LiveViewerUserModel(
      id: json['_id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['Email'] ?? '',
      userId: json['user_id'] ?? 0,
    );
  }
}
