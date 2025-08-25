import 'package:uuid/uuid.dart';

class School {
  final String id;
  String name;
  String activity; // e.g., CCA
  double hourlyRate; // for earnings calculation

  School({
    String? id,
    required this.name,
    this.activity = '',
    this.hourlyRate = 0.0,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'activity': activity,
    'hourlyRate': hourlyRate,
  };

  static School fromJson(Map<String, dynamic> j) => School(
    id: j['id'],
    name: j['name'],
    activity: j['activity'] ?? '',
    hourlyRate: (j['hourlyRate'] ?? 0).toDouble(),
  );
}
