import 'dart:convert';

class LeaderboardResMdl {
  final String? method;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final int? count;
  final List<LeaderboardRankingItem>? data;
  final CurrentUserRecord? currentUserRecord;

  LeaderboardResMdl({
    this.method,
    this.periodStart,
    this.periodEnd,
    this.count,
    this.data,
    this.currentUserRecord,
  });

  factory LeaderboardResMdl.fromRawJson(String str) =>
      LeaderboardResMdl.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory LeaderboardResMdl.fromJson(Map<String, dynamic> json) =>
      LeaderboardResMdl(
        method: json["method"],
        periodStart: json["period_start"] == null
            ? null
            : DateTime.parse(json["period_start"]),
        periodEnd: json["period_end"] == null
            ? null
            : DateTime.parse(json["period_end"]),
        count: json["count"],
        currentUserRecord: json["user_total"] == null
            ? null
            : CurrentUserRecord.fromJson(json["user_total"]),
        data: json["data"] == null
            ? []
            : List<LeaderboardRankingItem>.from(
                json["data"]!.map((x) => LeaderboardRankingItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "method": method,
        "period_start":
            "${periodStart!.year.toString().padLeft(4, '0')}-${periodStart!.month.toString().padLeft(2, '0')}-${periodStart!.day.toString().padLeft(2, '0')}",
        "period_end":
            "${periodEnd!.year.toString().padLeft(4, '0')}-${periodEnd!.month.toString().padLeft(2, '0')}-${periodEnd!.day.toString().padLeft(2, '0')}",
        "count": count,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class LeaderboardRankingItem {
  final String? userId;
  final String? name;
  final int? ordersCount;
  final bool? own;

  LeaderboardRankingItem({
    this.userId,
    this.name,
    this.ordersCount,
    this.own,
  });

  factory LeaderboardRankingItem.fromRawJson(String str) =>
      LeaderboardRankingItem.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory LeaderboardRankingItem.fromJson(Map<String, dynamic> json) =>
      LeaderboardRankingItem(
        userId: json["userId"],
        name: json["name"],
        ordersCount: json["orders_count"],
        own: json["own"],
      );

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "name": name,
        "orders_count": ordersCount,
        "own": own,
      };
}

class CurrentUserRecord {
  final String? name;
  final int? ordersCount;

  CurrentUserRecord({
    this.name,
    this.ordersCount,
  });

  factory CurrentUserRecord.fromRawJson(String str) =>
      CurrentUserRecord.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CurrentUserRecord.fromJson(Map<String, dynamic> json) =>
      CurrentUserRecord(
        name: json["userName"],
        ordersCount: json["orders_count"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "orders_count": ordersCount,
      };
}
