class Student {
  final String id;
  final String profileId;
  final String firstName;
  final String lastName;
  final String rollNumber;
  final String classId;
  final String schoolId;
  final String gender;
  final String fatherName;
  final String motherName;
  final String phoneNumber;
  final String? image;
  final String boarderType; // 'Day Scholar' | 'Day Boarder' | 'Full Boarder'
  final bool isActive;
  final String? deactivatedAt;
  final String? createdAt;
  final String? updatedAt;

  Student({
    required this.id,
    required this.profileId,
    required this.firstName,
    required this.lastName,
    required this.rollNumber,
    required this.classId,
    required this.schoolId,
    this.gender = 'Male',
    this.fatherName = '',
    this.motherName = '',
    this.phoneNumber = '',
    this.image,
    this.boarderType = 'Day Scholar',
    this.isActive = true,
    this.deactivatedAt,
    this.createdAt,
    this.updatedAt,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory Student.fromMap(String id, Map<String, dynamic> data) {
    return Student(
      id: id,
      profileId: data['profileId'] ?? '',
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      rollNumber: data['rollNumber'] ?? (data['rollNo'] ?? ''),
      classId: data['classId'] ?? '',
      schoolId: data['schoolId'] ?? 'default_school',
      gender: data['gender'] ?? 'Male',
      fatherName: data['fatherName'] ?? '',
      motherName: data['motherName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      image: data['image'],
      boarderType: data['boarderType'] ?? 'Day Scholar',
      isActive: data['isActive'] ?? true,
      deactivatedAt: data['deactivatedAt'],
      createdAt: data['createdAt'],
      updatedAt: data['updatedAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'profileId': profileId,
      'firstName': firstName,
      'lastName': lastName,
      'rollNumber': rollNumber,
      'classId': classId,
      'schoolId': schoolId,
      'gender': gender,
      'fatherName': fatherName,
      'motherName': motherName,
      'phoneNumber': phoneNumber,
      'image': image ?? '',
      'boarderType': boarderType,
      'isActive': isActive,
      'deactivatedAt': deactivatedAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt ?? DateTime.now().toIso8601String(),
    };
  }
}
