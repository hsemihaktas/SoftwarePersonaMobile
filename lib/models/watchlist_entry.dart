import 'package:material_ui/material_ui.dart';

enum WatchStatus {
  planToWatch,
  watching,
  watched;

  String get label => switch (this) {
        WatchStatus.planToWatch => 'İzlenecek',
        WatchStatus.watching => 'İzleniyor',
        WatchStatus.watched => 'İzlendi',
      };

  IconData get icon => switch (this) {
        WatchStatus.planToWatch => Icons.bookmark_rounded,
        WatchStatus.watching => Icons.play_circle_rounded,
        WatchStatus.watched => Icons.check_circle_rounded,
      };

  static WatchStatus fromName(String? value) {
    return WatchStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => WatchStatus.planToWatch,
    );
  }
}

class WatchlistEntry {
  final int showId;
  final WatchStatus status;
  final int? userRating; // 1–5 arası kişisel puan

  const WatchlistEntry({
    required this.showId,
    this.status = WatchStatus.planToWatch,
    this.userRating,
  });

  WatchlistEntry copyWith({
    WatchStatus? status,
    int? userRating,
    bool clearRating = false,
  }) {
    return WatchlistEntry(
      showId: showId,
      status: status ?? this.status,
      userRating: clearRating ? null : (userRating ?? this.userRating),
    );
  }

  factory WatchlistEntry.fromJson(Map<String, dynamic> json) {
    return WatchlistEntry(
      showId: (json['showId'] as num).toInt(),
      status: WatchStatus.fromName(json['status'] as String?),
      userRating: (json['userRating'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'showId': showId,
      'status': status.name,
      if (userRating != null) 'userRating': userRating,
    };
  }
}
