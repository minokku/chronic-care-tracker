class UserProfile {
  final String uid;
  final String name;
  final int? age;
  final String? gender;
  final String? diagnoses;
  final String? allergies;
  final String? doctorName;
  final String? doctorPhone;
  final String? emergencyContact;
  final String? bloodType;
  final String? caregiverCode;
  final String? photoPath; // local file path for profile photo

  UserProfile({required this.uid, required this.name, this.age, this.gender,
    this.diagnoses, this.allergies, this.doctorName, this.doctorPhone,
    this.emergencyContact, this.bloodType, this.caregiverCode, this.photoPath});

  UserProfile copyWith({String? uid, String? name, int? age, String? gender,
    String? diagnoses, String? allergies, String? doctorName, String? doctorPhone,
    String? emergencyContact, String? bloodType, String? caregiverCode, String? photoPath}) =>
    UserProfile(
      uid: uid ?? this.uid, name: name ?? this.name, age: age ?? this.age,
      gender: gender ?? this.gender, diagnoses: diagnoses ?? this.diagnoses,
      allergies: allergies ?? this.allergies, doctorName: doctorName ?? this.doctorName,
      doctorPhone: doctorPhone ?? this.doctorPhone,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      bloodType: bloodType ?? this.bloodType, caregiverCode: caregiverCode ?? this.caregiverCode,
      photoPath: photoPath ?? this.photoPath);

  Map<String, dynamic> toJson() => {
    'uid': uid, 'name': name, 'age': age, 'gender': gender,
    'diagnoses': diagnoses, 'allergies': allergies, 'doctorName': doctorName,
    'doctorPhone': doctorPhone, 'emergencyContact': emergencyContact,
    'bloodType': bloodType, 'caregiverCode': caregiverCode, 'photoPath': photoPath};

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    uid: json['uid'] ?? '', name: json['name'] ?? '', age: json['age'],
    gender: json['gender'], diagnoses: json['diagnoses'], allergies: json['allergies'],
    doctorName: json['doctorName'], doctorPhone: json['doctorPhone'],
    emergencyContact: json['emergencyContact'], bloodType: json['bloodType'],
    caregiverCode: json['caregiverCode'], photoPath: json['photoPath']);
}
