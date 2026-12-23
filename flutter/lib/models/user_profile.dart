class UserProfile {
  final String uid;
  final String email;
  final String displayName;
  final String role; // 'owner' | 'admin' | 'school_admin' | 'principal' | 'academic_coordinator' | 'class_teacher'
  final String status; // 'active' | 'pending'
  final String schoolId;
  final String schoolName;
  final String? assignedClassId;
  final String? assignedClassId2;
  final List<String> alternateClassIds;
  final List<String> coordinatorIds;
  final bool hasLeaveFeatureAccess;

  UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    this.status = 'active',
    this.schoolId = 'default_school',
    this.schoolName = 'Default School',
    this.assignedClassId,
    this.assignedClassId2,
    this.alternateClassIds = const [],
    this.coordinatorIds = const [],
    this.hasLeaveFeatureAccess = false,
  });

  bool get isOwnerOrAdmin => role == 'owner' || role == 'admin' || email == 'sekhar.root@gmail.com';
  bool get isClassTeacher => role == 'class_teacher';

  List<String> get authorizedClassIds {
    if (isOwnerOrAdmin) return [];
    final list = <String>[];
    if (assignedClassId != null && assignedClassId!.isNotEmpty) list.add(assignedClassId!);
    if (assignedClassId2 != null && assignedClassId2!.isNotEmpty) list.add(assignedClassId2!);
    list.addAll(alternateClassIds);
    return list;
  }

  factory UserProfile.fromMap(String uid, Map<String, dynamic> data) {
    return UserProfile(
      uid: uid,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? (data['email']?.split('@')[0] ?? 'User'),
      role: data['role'] ?? 'class_teacher',
      status: data['status'] ?? 'active',
      schoolId: data['schoolId'] ?? 'default_school',
      schoolName: data['schoolName'] ?? 'Default School',
      assignedClassId: data['assignedClassId'],
      assignedClassId2: data['assignedClassId2'],
      alternateClassIds: List<String>.from(data['alternateClassIds'] ?? []),
      coordinatorIds: List<String>.from(data['coordinatorIds'] ?? []),
      hasLeaveFeatureAccess: data['hasLeaveFeatureAccess'] == true,
    );
  }
}
