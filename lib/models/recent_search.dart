import 'package:hive/hive.dart';

part 'recent_search.g.dart';

@HiveType(typeId: 3)
class RecentSearch extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String? universityId;

  @HiveField(2)
  String searchTerm;

  @HiveField(3)
  DateTime timestamp;

  @HiveField(4)
  String userType; // "student" or "counselor"

  RecentSearch({
    required this.id,
    this.universityId,
    required this.searchTerm,
    DateTime? timestamp,
    this.userType = 'student',
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'universityId': universityId,
      'searchTerm': searchTerm,
      'timestamp': timestamp.toIso8601String(),
      'userType': userType,
    };
  }

  factory RecentSearch.fromMap(Map<String, dynamic> map) {
    return RecentSearch(
      id: map['id'] ?? 0,
      universityId: map['universityId'],
      searchTerm: map['searchTerm'] ?? '',
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'])
          : DateTime.now(),
      userType: map['userType'] ?? 'student',
    );
  }
}
