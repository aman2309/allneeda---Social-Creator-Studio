class ReelAnalyticsModel {
  final bool success;
  final String message;
  final ReelAnalyticsData? data;
  final String? timestamp;

  ReelAnalyticsModel({
    required this.success,
    required this.message,
    this.data,
    this.timestamp,
  });

  factory ReelAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return ReelAnalyticsModel(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data: json["data"] != null
          ? ReelAnalyticsData.fromJson(json["data"])
          : null,
      timestamp: json["timestamp"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "success": success,
      "message": message,
      "data": data?.toJson(),
      "timestamp": timestamp,
    };
  }
}

class ReelAnalyticsData {
  final int realPostId;
  final int period;
  final String startDate;
  final String endDate;
  final ReelStats stats;
  final List<ViewInsight> viewsInsights;

  ReelAnalyticsData({
    required this.realPostId,
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.stats,
    required this.viewsInsights,
  });

  factory ReelAnalyticsData.fromJson(Map<String, dynamic> json) {
    return ReelAnalyticsData(
      realPostId: json["Real_Post_id"] ?? 0,
      period: json["period"] ?? 0,
      startDate: json["startDate"] ?? "",
      endDate: json["endDate"] ?? "",
      stats: ReelStats.fromJson(json["stats"] ?? {}),
      viewsInsights: (json["viewsInsights"] as List? ?? [])
          .map((e) => ViewInsight.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "Real_Post_id": realPostId,
      "period": period,
      "startDate": startDate,
      "endDate": endDate,
      "stats": stats.toJson(),
      "viewsInsights": viewsInsights.map((e) => e.toJson()).toList(),
    };
  }
}

class ReelStats {
  final AnalyticsItem views;
  final AnalyticsItem likes;
  final AnalyticsItem comments;
  final AnalyticsItem shares;
  final AnalyticsItem saved;

  ReelStats({
    required this.views,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.saved,
  });

  factory ReelStats.fromJson(Map<String, dynamic> json) {
    return ReelStats(
      views: AnalyticsItem.fromJson(json["views"] ?? {}),
      likes: AnalyticsItem.fromJson(json["likes"] ?? {}),
      comments: AnalyticsItem.fromJson(json["comments"] ?? {}),
      shares: AnalyticsItem.fromJson(json["shares"] ?? {}),
      saved: AnalyticsItem.fromJson(json["saved"] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "views": views.toJson(),
      "likes": likes.toJson(),
      "comments": comments.toJson(),
      "shares": shares.toJson(),
      "saved": saved.toJson(),
    };
  }
}

class AnalyticsItem {
  final int count;
  final double percentageChange;
  final String trend;

  AnalyticsItem({
    required this.count,
    required this.percentageChange,
    required this.trend,
  });

  factory AnalyticsItem.fromJson(Map<String, dynamic> json) {
    return AnalyticsItem(
      count: json["count"] ?? 0,
      percentageChange:
      (json["percentageChange"] ?? 0).toDouble(),
      trend: json["trend"] ?? "up",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "count": count,
      "percentageChange": percentageChange,
      "trend": trend,
    };
  }

  bool get isUp => trend.toLowerCase() == "up";
}

class ViewInsight {
  final String date;
  final String label;
  final int views;

  ViewInsight({
    required this.date,
    required this.label,
    required this.views,
  });

  factory ViewInsight.fromJson(Map<String, dynamic> json) {
    return ViewInsight(
      date: json["date"] ?? "",
      label: json["label"] ?? "",
      views: json["views"] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "date": date,
      "label": label,
      "views": views,
    };
  }
}