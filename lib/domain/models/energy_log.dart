import 'energy_level.dart';

/// Daily energy level log
class EnergyLog {
  final String id;
  final DateTime date;
  final EnergyLevel level;
  final DateTime loggedAt;

  EnergyLog({
    required this.id,
    required this.date,
    required this.level,
    required this.loggedAt,
  });

  EnergyLog copyWith({
    String? id,
    DateTime? date,
    EnergyLevel? level,
    DateTime? loggedAt,
  }) {
    return EnergyLog(
      id: id ?? this.id,
      date: date ?? this.date,
      level: level ?? this.level,
      loggedAt: loggedAt ?? this.loggedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'level': level.name,
      'loggedAt': loggedAt.toIso8601String(),
    };
  }

  factory EnergyLog.fromJson(Map<String, dynamic> json) {
    return EnergyLog(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      level: EnergyLevel.values.firstWhere(
        (e) => e.name == json['level'],
      ),
      loggedAt: DateTime.parse(json['loggedAt'] as String),
    );
  }
}

