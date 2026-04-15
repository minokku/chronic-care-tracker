class SymptomEntry {
  final String id;
  final DateTime date;
  final int mood; // 1-5 scale
  final List<String> symptoms;
  final String? notes;
  final int? painLevel; // 1-10

  SymptomEntry({required this.id, required this.date, required this.mood,
    required this.symptoms, this.notes, this.painLevel});

  static const List<String> commonSymptoms = [
    'Headache', 'Nausea', 'Fatigue', 'Dizziness', 'Insomnia',
    'Joint pain', 'Muscle pain', 'Shortness of breath', 'Chest pain',
    'Stomach ache', 'Fever', 'Cough', 'Anxiety', 'Appetite loss'];

  static const List<String> moodLabels = ['Awful', 'Bad', 'Okay', 'Good', 'Great'];
  static const List<String> moodEmojis = ['😞', '😟', '😐', '🙂', '😊'];

  Map<String, dynamic> toJson() => {
    'id': id, 'date': date.toIso8601String(), 'mood': mood,
    'symptoms': symptoms, 'notes': notes, 'painLevel': painLevel};

  factory SymptomEntry.fromJson(Map<String, dynamic> json) => SymptomEntry(
    id: json['id'] ?? '', date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
    mood: json['mood'] ?? 3, symptoms: List<String>.from(json['symptoms'] ?? []),
    notes: json['notes'], painLevel: json['painLevel']);
}
