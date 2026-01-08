import 'package:hive/hive.dart';

part 'app_settings.g.dart';

@HiveType(typeId: 2)
class AppSettings extends HiveObject {
  @HiveField(0)
  int id;

  @HiveField(1)
  String counselorPIN;

  @HiveField(2)
  String language; // "en" or "fr"

  @HiveField(3)
  String themeMode; // "light" or "dark"

  @HiveField(4)
  DateTime? lastSync;

  AppSettings({
    this.id = 1,
    this.counselorPIN = '1234',
    this.language = 'en',
    this.themeMode = 'light',
    this.lastSync,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'counselorPIN': counselorPIN,
      'language': language,
      'themeMode': themeMode,
      'lastSync': lastSync?.toIso8601String(),
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      id: map['id'] ?? 1,
      counselorPIN: map['counselorPIN'] ?? '1234',
      language: map['language'] ?? 'en',
      themeMode: map['themeMode'] ?? 'light',
      lastSync: map['lastSync'] != null
          ? DateTime.parse(map['lastSync'])
          : null,
    );
  }

  AppSettings copyWith({
    int? id,
    String? counselorPIN,
    String? language,
    String? themeMode,
    DateTime? lastSync,
  }) {
    return AppSettings(
      id: id ?? this.id,
      counselorPIN: counselorPIN ?? this.counselorPIN,
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      lastSync: lastSync ?? this.lastSync,
    );
  }
}
