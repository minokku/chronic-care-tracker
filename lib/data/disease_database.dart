class DiseaseInfo {
  final String id;
  final String name;
  final String nameRu;
  final String category;
  final String description;
  final List<String> symptoms;
  final List<String> commonMedications;
  final String? advice;

  const DiseaseInfo({required this.id, required this.name, required this.nameRu,
    required this.category, required this.description, required this.symptoms,
    required this.commonMedications, this.advice});
}

class DiseaseDatabase {
  static const List<DiseaseInfo> diseases = [
    // ── Cardiovascular ──
    DiseaseInfo(id: 'hypertension', name: 'Hypertension', nameRu: 'Гипертония',
      category: 'Cardiovascular',
      description: 'Persistently elevated blood pressure in the arteries. A major risk factor for heart disease and stroke.',
      symptoms: ['Headache', 'Dizziness', 'Blurred vision', 'Chest pain', 'Shortness of breath'],
      commonMedications: ['Lisinopril', 'Amlodipine', 'Losartan', 'Metoprolol', 'Hydrochlorothiazide'],
      advice: 'Monitor blood pressure daily. Reduce sodium intake. Exercise regularly.'),
    DiseaseInfo(id: 'heart_failure', name: 'Heart Failure', nameRu: 'Сердечная недостаточность',
      category: 'Cardiovascular',
      description: 'The heart cannot pump blood efficiently to meet the body needs.',
      symptoms: ['Shortness of breath', 'Fatigue', 'Swollen legs', 'Rapid heartbeat', 'Persistent cough'],
      commonMedications: ['Enalapril', 'Carvedilol', 'Furosemide', 'Spironolactone', 'Digoxin'],
      advice: 'Limit fluid and salt intake. Weigh yourself daily. Report sudden weight gain.'),
    DiseaseInfo(id: 'coronary_artery', name: 'Coronary Artery Disease', nameRu: 'ИБС',
      category: 'Cardiovascular',
      description: 'Narrowing of coronary arteries reducing blood flow to the heart muscle.',
      symptoms: ['Chest pain (angina)', 'Shortness of breath', 'Fatigue', 'Heart palpitations'],
      commonMedications: ['Aspirin', 'Atorvastatin', 'Metoprolol', 'Nitroglycerin', 'Clopidogrel'],
      advice: 'Take medications as prescribed. Avoid heavy meals before physical activity.'),

    // ── Endocrine ──
    DiseaseInfo(id: 'diabetes_type2', name: 'Type 2 Diabetes', nameRu: 'Сахарный диабет 2 типа',
      category: 'Endocrine',
      description: 'Chronic condition affecting the way the body processes blood sugar (glucose).',
      symptoms: ['Increased thirst', 'Frequent urination', 'Fatigue', 'Blurred vision', 'Slow wound healing'],
      commonMedications: ['Metformin', 'Glimepiride', 'Sitagliptin', 'Empagliflozin', 'Insulin glargine'],
      advice: 'Monitor blood glucose regularly. Follow a balanced diet. Exercise 150 min/week.'),
    DiseaseInfo(id: 'diabetes_type1', name: 'Type 1 Diabetes', nameRu: 'Сахарный диабет 1 типа',
      category: 'Endocrine',
      description: 'Autoimmune condition where the pancreas produces little or no insulin.',
      symptoms: ['Extreme thirst', 'Frequent urination', 'Weight loss', 'Fatigue', 'Nausea'],
      commonMedications: ['Insulin lispro', 'Insulin glargine', 'Insulin aspart', 'Insulin detemir'],
      advice: 'Monitor blood sugar before and after meals. Carry glucose tablets for emergencies.'),
    DiseaseInfo(id: 'hypothyroidism', name: 'Hypothyroidism', nameRu: 'Гипотиреоз',
      category: 'Endocrine',
      description: 'Underactive thyroid gland producing insufficient thyroid hormones.',
      symptoms: ['Fatigue', 'Weight gain', 'Cold intolerance', 'Dry skin', 'Depression'],
      commonMedications: ['Levothyroxine'],
      advice: 'Take levothyroxine on empty stomach. Get thyroid levels checked every 6-12 months.'),

    // ── Respiratory ──
    DiseaseInfo(id: 'asthma', name: 'Asthma', nameRu: 'Бронхиальная астма',
      category: 'Respiratory',
      description: 'Chronic inflammatory disease of the airways causing breathing difficulties.',
      symptoms: ['Wheezing', 'Shortness of breath', 'Chest tightness', 'Coughing (especially at night)'],
      commonMedications: ['Salbutamol', 'Fluticasone', 'Montelukast', 'Budesonide', 'Formoterol'],
      advice: 'Always carry rescue inhaler. Avoid known triggers. Use peak flow meter regularly.'),
    DiseaseInfo(id: 'copd', name: 'COPD', nameRu: 'ХОБЛ',
      category: 'Respiratory',
      description: 'Chronic obstructive pulmonary disease — progressive lung disease causing airflow limitation.',
      symptoms: ['Chronic cough', 'Shortness of breath', 'Wheezing', 'Mucus production', 'Fatigue'],
      commonMedications: ['Tiotropium', 'Salbutamol', 'Fluticasone', 'Roflumilast', 'Prednisolone'],
      advice: 'Quit smoking. Get annual flu and pneumonia vaccines. Practice breathing exercises.'),

    // ── Gastrointestinal ──
    DiseaseInfo(id: 'gerd', name: 'GERD (Acid Reflux)', nameRu: 'ГЭРБ',
      category: 'Gastrointestinal',
      description: 'Gastroesophageal reflux disease — stomach acid frequently flows back into the esophagus.',
      symptoms: ['Heartburn', 'Regurgitation', 'Difficulty swallowing', 'Chest pain', 'Chronic cough'],
      commonMedications: ['Omeprazole', 'Esomeprazole', 'Ranitidine', 'Antacids', 'Pantoprazole'],
      advice: 'Avoid eating 3 hours before bed. Elevate head of bed. Avoid trigger foods.'),
    DiseaseInfo(id: 'ibs', name: 'Irritable Bowel Syndrome', nameRu: 'Синдром раздражённого кишечника',
      category: 'Gastrointestinal',
      description: 'Chronic disorder affecting the large intestine, causing cramping and bowel changes.',
      symptoms: ['Abdominal pain', 'Bloating', 'Diarrhea', 'Constipation', 'Gas'],
      commonMedications: ['Mebeverine', 'Loperamide', 'Linaclotide', 'Dicyclomine', 'Psyllium'],
      advice: 'Keep a food diary. Manage stress. Eat smaller, more frequent meals.'),

    // ── Mental Health ──
    DiseaseInfo(id: 'depression', name: 'Depression', nameRu: 'Депрессия',
      category: 'Mental Health',
      description: 'Persistent feelings of sadness and loss of interest affecting daily functioning.',
      symptoms: ['Persistent sadness', 'Loss of interest', 'Sleep changes', 'Fatigue', 'Difficulty concentrating'],
      commonMedications: ['Sertraline', 'Fluoxetine', 'Escitalopram', 'Venlafaxine', 'Bupropion'],
      advice: 'Take medication at the same time daily. Never stop abruptly. Seek therapy support.'),
    DiseaseInfo(id: 'anxiety', name: 'Generalized Anxiety', nameRu: 'Тревожное расстройство',
      category: 'Mental Health',
      description: 'Excessive worry and anxiety about many different things, difficult to control.',
      symptoms: ['Excessive worry', 'Restlessness', 'Muscle tension', 'Sleep problems', 'Irritability'],
      commonMedications: ['Sertraline', 'Buspirone', 'Escitalopram', 'Duloxetine', 'Hydroxyzine'],
      advice: 'Practice relaxation techniques. Limit caffeine. Maintain regular sleep schedule.'),

    // ── Musculoskeletal ──
    DiseaseInfo(id: 'rheumatoid_arthritis', name: 'Rheumatoid Arthritis', nameRu: 'Ревматоидный артрит',
      category: 'Musculoskeletal',
      description: 'Autoimmune disorder causing chronic inflammation of the joints.',
      symptoms: ['Joint pain', 'Swelling', 'Stiffness (morning)', 'Fatigue', 'Fever'],
      commonMedications: ['Methotrexate', 'Hydroxychloroquine', 'Prednisone', 'Sulfasalazine', 'Ibuprofen'],
      advice: 'Take methotrexate as scheduled. Report unusual bleeding or infections immediately.'),
    DiseaseInfo(id: 'osteoporosis', name: 'Osteoporosis', nameRu: 'Остеопороз',
      category: 'Musculoskeletal',
      description: 'Weakening of bones, making them fragile and more likely to break.',
      symptoms: ['Back pain', 'Loss of height', 'Stooped posture', 'Bone fractures'],
      commonMedications: ['Alendronate', 'Calcium + Vitamin D', 'Risedronate', 'Denosumab'],
      advice: 'Take bisphosphonates on empty stomach with water. Stay upright for 30 min after.'),

    // ── Kidney ──
    DiseaseInfo(id: 'ckd', name: 'Chronic Kidney Disease', nameRu: 'Хроническая болезнь почек',
      category: 'Kidney',
      description: 'Gradual loss of kidney function over time, potentially leading to kidney failure.',
      symptoms: ['Fatigue', 'Swelling', 'Changes in urination', 'Nausea', 'High blood pressure'],
      commonMedications: ['Lisinopril', 'Furosemide', 'Erythropoietin', 'Sodium bicarbonate', 'Calcium acetate'],
      advice: 'Limit protein and potassium intake. Monitor fluid intake. Get regular kidney function tests.'),

    // ── Neurological ──
    DiseaseInfo(id: 'epilepsy', name: 'Epilepsy', nameRu: 'Эпилепсия',
      category: 'Neurological',
      description: 'Neurological disorder causing recurrent unprovoked seizures.',
      symptoms: ['Seizures', 'Confusion', 'Staring spells', 'Uncontrollable jerking', 'Loss of consciousness'],
      commonMedications: ['Valproate', 'Levetiracetam', 'Carbamazepine', 'Lamotrigine', 'Phenytoin'],
      advice: 'Never skip doses. Avoid sleep deprivation. Carry medical ID.'),
    DiseaseInfo(id: 'migraine', name: 'Chronic Migraine', nameRu: 'Мигрень',
      category: 'Neurological',
      description: 'Recurring severe headaches often accompanied by nausea and sensitivity to light.',
      symptoms: ['Severe headache', 'Nausea', 'Light sensitivity', 'Aura', 'Vomiting'],
      commonMedications: ['Sumatriptan', 'Topiramate', 'Propranolol', 'Amitriptyline', 'Ibuprofen'],
      advice: 'Keep a headache diary. Identify and avoid triggers. Take acute medications early.'),
  ];

  static List<String> get categories =>
    diseases.map((d) => d.category).toSet().toList()..sort();

  static List<DiseaseInfo> byCategory(String cat) =>
    diseases.where((d) => d.category == cat).toList();

  static List<DiseaseInfo> search(String query) {
    final q = query.toLowerCase();
    return diseases.where((d) =>
      d.name.toLowerCase().contains(q) ||
      d.nameRu.toLowerCase().contains(q) ||
      d.symptoms.any((s) => s.toLowerCase().contains(q)) ||
      d.commonMedications.any((m) => m.toLowerCase().contains(q))
    ).toList();
  }

  static DiseaseInfo? findById(String id) {
    try { return diseases.firstWhere((d) => d.id == id); }
    catch (_) { return null; }
  }
}
