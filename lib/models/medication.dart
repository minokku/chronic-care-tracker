class Medication {
  final String id;
  final String name;
  final String dosage;
  final String schedule;
  final bool taken;
  final String? notes;
  final DateTime createdAt;
  final List<Map<String, dynamic>> history;
  final int? totalPills;
  final int? pillsRemaining;
  final int pillsPerDose;
  final String? category; // e.g. 'antibiotic', 'painkiller'

  Medication({
    required this.id, required this.name, required this.dosage,
    required this.schedule, this.taken = false, this.notes,
    DateTime? createdAt, List<Map<String, dynamic>>? history,
    this.totalPills, this.pillsRemaining, this.pillsPerDose = 1,
    this.category,
  })  : createdAt = createdAt ?? DateTime.now(),
        history = history ?? [];

  List<Map<String, int>> get scheduleTimes {
    if (schedule.trim().isEmpty) return [];
    return schedule.split(',').map((t) {
      final p = t.trim().split(':');
      if (p.length != 2) return {'hour': 8, 'minute': 0};
      return {'hour': int.tryParse(p[0]) ?? 8, 'minute': int.tryParse(p[1]) ?? 0};
    }).toList();
  }

  int get dosesPerDay => scheduleTimes.length;

  int get daysUntilRefill {
    if (pillsRemaining == null || dosesPerDay == 0) return -1;
    final daily = dosesPerDay * pillsPerDose;
    if (daily == 0) return -1;
    return (pillsRemaining! / daily).floor();
  }

  bool get needsRefill => daysUntilRefill >= 0 && daysUntilRefill <= 5;

  /// Count of doses taken late (more than 30 min after scheduled time)
  int get lateDoses {
    return history.where((h) => h['late'] == true).length;
  }

  /// Count of completely missed doses (marked as not taken)
  int get missedDoses {
    return history.where((h) => h['taken'] == false).length;
  }

  int get currentStreak {
    if (history.isEmpty) return 0;
    int streak = 0;
    for (int day = 0; day < 365; day++) {
      final d = DateTime.now().subtract(Duration(days: day));
      final ds = DateTime(d.year, d.month, d.day);
      final de = ds.add(const Duration(days: 1));
      final hasTaken = history.any((h) {
        final hd = DateTime.tryParse(h['date'] ?? '');
        return hd != null && hd.isAfter(ds) && hd.isBefore(de) && h['taken'] == true;
      });
      if (hasTaken) { streak++; } else if (day > 0) { break; }
    }
    return streak;
  }

  double adherenceForDays(int days) {
    if (history.isEmpty) return 0;
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final recent = history.where((h) {
      final d = DateTime.tryParse(h['date'] ?? '');
      return d != null && d.isAfter(cutoff);
    }).toList();
    if (recent.isEmpty) return 0;
    return recent.where((h) => h['taken'] == true).length / recent.length;
  }

  Medication copyWith({
    String? id, String? name, String? dosage, String? schedule,
    bool? taken, String? notes, DateTime? createdAt,
    List<Map<String, dynamic>>? history,
    int? totalPills, int? pillsRemaining, int? pillsPerDose,
    String? category,
  }) => Medication(
    id: id ?? this.id, name: name ?? this.name,
    dosage: dosage ?? this.dosage, schedule: schedule ?? this.schedule,
    taken: taken ?? this.taken, notes: notes ?? this.notes,
    createdAt: createdAt ?? this.createdAt,
    history: history ?? List.from(this.history),
    totalPills: totalPills ?? this.totalPills,
    pillsRemaining: pillsRemaining ?? this.pillsRemaining,
    pillsPerDose: pillsPerDose ?? this.pillsPerDose,
    category: category ?? this.category,
  );

  /// Record a take event, checking if it's late
  Medication recordEvent(bool wasTaken, {bool? isLate}) {
    final newHistory = List<Map<String, dynamic>>.from(history);
    newHistory.add({
      'date': DateTime.now().toIso8601String(),
      'taken': wasTaken,
      'late': isLate ?? _checkIfLate(),
    });
    int? newRemaining = pillsRemaining;
    if (wasTaken && newRemaining != null) {
      newRemaining = (newRemaining - pillsPerDose).clamp(0, totalPills ?? 99999);
    }
    return copyWith(taken: wasTaken, history: newHistory, pillsRemaining: newRemaining);
  }

  /// Check if current time is past any scheduled time by >30 min
  bool _checkIfLate() {
    final now = DateTime.now();
    for (final t in scheduleTimes) {
      final scheduled = DateTime(now.year, now.month, now.day, t['hour']!, t['minute']!);
      final diff = now.difference(scheduled).inMinutes;
      if (diff > 30 && diff < 720) return true; // late if >30min but <12h
    }
    return false;
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'dosage': dosage, 'schedule': schedule,
    'taken': taken, 'notes': notes, 'createdAt': createdAt.toIso8601String(),
    'history': history, 'totalPills': totalPills,
    'pillsRemaining': pillsRemaining, 'pillsPerDose': pillsPerDose,
    'category': category,
  };

  factory Medication.fromJson(Map<String, dynamic> json) => Medication(
    id: json['id'] ?? '', name: json['name'] ?? '',
    dosage: json['dosage'] ?? '', schedule: json['schedule'] ?? '',
    taken: json['taken'] ?? false, notes: json['notes'],
    createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) ?? DateTime.now() : DateTime.now(),
    history: List<Map<String, dynamic>>.from(json['history'] ?? []),
    totalPills: json['totalPills'], pillsRemaining: json['pillsRemaining'],
    pillsPerDose: json['pillsPerDose'] ?? 1, category: json['category'],
  );
}
