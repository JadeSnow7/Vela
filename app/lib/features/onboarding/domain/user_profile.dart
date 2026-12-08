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
       createdAtUtc = createdAtUtc.toUtc();

  final int birthYear, birthMonth, birthDay, birthHour, birthMinute;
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

  Map<String, Object> toJson() => {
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

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    birthYear: json['birthYear'] as int,
    birthMonth: json['birthMonth'] as int,
    birthDay: json['birthDay'] as int,
    birthHour: json['birthHour'] as int,
    birthMinute: json['birthMinute'] as int,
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
