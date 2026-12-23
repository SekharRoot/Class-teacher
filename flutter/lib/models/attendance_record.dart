class AttendanceRecord {
  final String status; // 'present' | 'absent' | 'leave' | ''
  final String classId;
  final String boarderType;

  AttendanceRecord({
    required this.status,
    required this.classId,
    this.boarderType = 'Day Scholar',
  });

  factory AttendanceRecord.fromDynamic(dynamic val, String defaultClassId) {
    if (val is Map<String, dynamic>) {
      return AttendanceRecord(
        status: (val['status'] ?? '').toString().toLowerCase(),
        classId: val['classId'] ?? defaultClassId,
        boarderType: val['boarderType'] ?? 'Day Scholar',
      );
    } else if (val is String) {
      return AttendanceRecord(
        status: val.toLowerCase(),
        classId: defaultClassId,
      );
    }
    return AttendanceRecord(status: '', classId: defaultClassId);
  }

  Map<String, dynamic> toMap() {
    return {
      'status': status,
      'classId': classId,
      'boarderType': boarderType,
    };
  }
}

class AttendanceSummary {
  final String date;
  final String schoolId;
  final int totalClasses;
  final int totalStudents;
  final int todayAttendanceRate;
  final int todayPresentCount;
  final int todayAbsentCount;
  final int todayLeaveCount;

  AttendanceSummary({
    required this.date,
    required this.schoolId,
    required this.totalClasses,
    required this.totalStudents,
    required this.todayAttendanceRate,
    required this.todayPresentCount,
    required this.todayAbsentCount,
    required this.todayLeaveCount,
  });

  factory AttendanceSummary.fromMap(Map<String, dynamic> data) {
    final stats = data['stats'] as Map<String, dynamic>? ?? {};
    return AttendanceSummary(
      date: data['date'] ?? '',
      schoolId: data['schoolId'] ?? '',
      totalClasses: stats['totalClasses'] ?? 0,
      totalStudents: stats['totalStudents'] ?? 0,
      todayAttendanceRate: stats['todayAttendanceRate'] ?? 0,
      todayPresentCount: stats['todayPresentCount'] ?? 0,
      todayAbsentCount: stats['todayAbsentCount'] ?? 0,
      todayLeaveCount: stats['todayLeaveCount'] ?? 0,
    );
  }
}
