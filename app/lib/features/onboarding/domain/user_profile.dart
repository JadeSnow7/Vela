import '../../bazi/bazi.dart';

class UserProfile {
  UserProfile({
    required this.birthYear,
    required this.birthMonth,
    required this.birthDay,
    required this.birthHour,
    required this.birthMinute,
    required this.birthCityId,
    required this.birthCityZhName,
    required this.birthCityEnName,
    required this.birthTimeZoneId,
    required this.birthLongitude,
    required Map<String, String> realityAnswers,
    required this.vision90Days,
    required DateTime createdAtUtc,
  }) : realityAnswers = Map.unmodifiable(realityAnswers),
       createdAtUtc = createdAtUtc.toUtc() {
    BirthInput.validateTime(birthHour, birthMinute);
  }

  final int birthYear, birthMonth, birthDay;
  final int? birthHour, birthMinute;
  bool get hasBirthTime => birthHour != null && birthMinute != null;
  final String birthCityId, birthCityZhName, birthCityEnName, birthTimeZoneId;
  final double birthLongitude;
  final Map<String, String> realityAnswers;
  final String vision90Days;
  final DateTime createdAtUtc;

  BirthInput toBirthInput() => BirthInput(
    year: birthYear,
    month: birthMonth,
    day: birthDay,
    hour: birthHour,
    minute: birthMinute,
    timeZoneId: birthTimeZoneId,
    longitude: birthLongitude,
  );

  BaziChart calculateChart() => BaziCalculator.calculate(toBirthInput());

  Map<String, Object?> toDatabaseRow() => {
    'birth_year': birthYear,
    'birth_month': birthMonth,
    'birth_day': birthDay,
    'birth_hour': birthHour,
    'birth_minute': birthMinute,
    'birth_city_id': birthCityId,
    'birth_city_zh_name': birthCityZhName,
    'birth_city_en_name': birthCityEnName,
    'birth_time_zone_id': birthTimeZoneId,
    'birth_longitude': birthLongitude,
    'reality_answers': realityAnswers,
    'vision_90_days': vision90Days,
    'created_at': createdAtUtc.toIso8601String(),
  };

  Map<String, Object?> toJson() => {
    'birthYear': birthYear,
    'birthMonth': birthMonth,
    'birthDay': birthDay,
    'birthHour': birthHour,
    'birthMinute': birthMinute,
    'birthCityId': birthCityId,
    'birthCityZhName': birthCityZhName,
    'birthCityEnName': birthCityEnName,
    'birthTimeZoneId': birthTimeZoneId,
    'birthLongitude': birthLongitude,
    'realityAnswers': realityAnswers,
    'vision90Days': vision90Days,
    'createdAtUtc': createdAtUtc.toIso8601String(),
  };

  factory UserProfile.fromDatabaseRow(Map<String, dynamic> row) =>
      UserProfile.fromJson({
        'birthYear': row['birth_year'],
        'birthMonth': row['birth_month'],
        'birthDay': row['birth_day'],
        'birthHour': row['birth_hour'],
        'birthMinute': row['birth_minute'],
        'birthCityId': row['birth_city_id'],
        'birthCityZhName': row['birth_city_zh_name'],
        'birthCityEnName': row['birth_city_en_name'],
        'birthTimeZoneId': row['birth_time_zone_id'],
        'birthLongitude': row['birth_longitude'],
        'realityAnswers': row['reality_answers'],
        'vision90Days': row['vision_90_days'],
        'createdAtUtc': row['created_at'],
      });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    birthYear: json['birthYear'] as int,
    birthMonth: json['birthMonth'] as int,
    birthDay: json['birthDay'] as int,
    birthHour: json['birthHour'] as int?,
    birthMinute: json['birthMinute'] as int?,
    birthCityId: json['birthCityId'] as String,
    birthCityZhName: json['birthCityZhName'] as String,
    birthCityEnName: json['birthCityEnName'] as String,
    birthTimeZoneId: json['birthTimeZoneId'] as String,
    birthLongitude: (json['birthLongitude'] as num).toDouble(),
    realityAnswers: Map<String, String>.from(json['realityAnswers'] as Map),
    vision90Days: json['vision90Days'] as String,
    createdAtUtc: DateTime.parse(json['createdAtUtc'] as String),
  );
}
