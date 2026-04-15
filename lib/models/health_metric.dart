class HealthMetric {
  final String id;
  final String type;
  final String value;
  final String? unit;
  final String? notes;
  final DateTime date;

  HealthMetric({required this.id, required this.type, required this.value,
    this.unit, this.notes, required this.date});

  String get displayType {
    const map = {'blood_pressure': 'Blood Pressure', 'heart_rate': 'Heart Rate',
      'glucose': 'Glucose', 'weight': 'Weight', 'temperature': 'Temperature', 'oxygen': 'SpO2'};
    return map[type] ?? type;
  }

  static String defaultUnit(String type) {
    const map = {'blood_pressure': 'mmHg', 'heart_rate': 'bpm',
      'glucose': 'mg/dL', 'weight': 'kg', 'temperature': '°C', 'oxygen': '%'};
    return map[type] ?? '';
  }

  static const List<String> availableTypes = [
    'blood_pressure', 'heart_rate', 'glucose', 'weight', 'temperature', 'oxygen'];

  String get displayValue => '$value ${unit ?? defaultUnit(type)}';

  Map<String, dynamic> toJson() => {
    'id': id, 'type': type, 'value': value, 'unit': unit, 'notes': notes,
    'date': date.toIso8601String()};

  factory HealthMetric.fromJson(Map<String, dynamic> json) => HealthMetric(
    id: json['id'] ?? '', type: json['type'] ?? '', value: json['value'] ?? '',
    unit: json['unit'], notes: json['notes'],
    date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now());
}
