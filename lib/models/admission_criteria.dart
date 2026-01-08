import 'package:hive/hive.dart';

part 'admission_criteria.g.dart';

@HiveType(typeId: 0)
class AdmissionCriteria extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String universityId;

  @HiveField(2)
  String name;

  @HiveField(3)
  String value;

  @HiveField(4)
  double weight; // Importance weight (0.0-1.0)

  @HiveField(5)
  String? sourceUrl;

  @HiveField(6)
  bool isRequired;

  @HiveField(7)
  String? note;

  AdmissionCriteria({
    required this.id,
    required this.universityId,
    required this.name,
    required this.value,
    required this.weight,
    this.sourceUrl,
    this.isRequired = false,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'universityId': universityId,
      'name': name,
      'value': value,
      'weight': weight,
      'sourceUrl': sourceUrl,
      'isRequired': isRequired,
      'note': note,
    };
  }

  factory AdmissionCriteria.fromMap(Map<String, dynamic> map) {
    return AdmissionCriteria(
      id: map['id'] ?? '',
      universityId: map['universityId'] ?? '',
      name: map['name'] ?? '',
      value: map['value'] ?? '',
      weight: (map['weight'] ?? 0.0).toDouble(),
      sourceUrl: map['sourceUrl'],
      isRequired: map['isRequired'] ?? false,
      note: map['note'],
    );
  }

  AdmissionCriteria copyWith({
    String? id,
    String? universityId,
    String? name,
    String? value,
    double? weight,
    String? sourceUrl,
    bool? isRequired,
    String? note,
  }) {
    return AdmissionCriteria(
      id: id ?? this.id,
      universityId: universityId ?? this.universityId,
      name: name ?? this.name,
      value: value ?? this.value,
      weight: weight ?? this.weight,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      isRequired: isRequired ?? this.isRequired,
      note: note ?? this.note,
    );
  }
}
