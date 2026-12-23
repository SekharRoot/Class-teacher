import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/firebase_config.dart';
import '../models/student.dart';
import '../models/class_model.dart';
import '../models/attendance_record.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseConfig.firestore;

  /// Fetches all classes for a specific school.
  Future<List<ClassModel>> getClasses(String schoolId) async {
    try {
      final snapshot = await _db.collection('schools').doc(schoolId).collection('classes').get();
      return snapshot.docs.map((doc) => ClassModel.fromMap(doc.id, doc.data())).toList();
    } catch (e) {
      print('[FirestoreService] getClasses error: $e');
      return [];
    }
  }

  /// Fetches all students for a specific class in a school.
  Future<List<Student>> getStudentsByClass(String schoolId, String classId) async {
    try {
      final cId = classId.isEmpty ? 'unassigned' : classId;
      final snapshot = await _db
          .collection('schools')
          .doc(schoolId)
          .collection('classes')
          .doc(cId)
          .collection('students')
          .where('isActive', isEqualTo: true)
          .get();

      final list = snapshot.docs.map((doc) => Student.fromMap(doc.id, doc.data())).toList();
      list.sort((a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()));
      return list;
    } catch (e) {
      print('[FirestoreService] getStudentsByClass error: $e');
      return [];
    }
  }

  /// Fetches daily attendance mapping for a class on a specific date.
  Future<Map<String, AttendanceRecord>> getClassAttendance(
    String schoolId,
    String classId,
    String dateString,
  ) async {
    try {
      final cId = classId.isEmpty ? 'unassigned' : classId;
      final docSnap = await _db
          .collection('schools')
          .doc(schoolId)
          .collection('classes')
          .doc(cId)
          .collection('attendance')
          .doc(dateString)
          .get();

      if (!docSnap.exists) return {};
      final data = docSnap.data() ?? {};
      final result = <String, AttendanceRecord>{};

      data.forEach((studentId, val) {
        if (studentId == '_meta' ||
            studentId == 'dayReason' ||
            studentId == 'dayReasonType' ||
            studentId == 'isHoliday' ||
            studentId == 'updatedAt' ||
            studentId == 'classId') {
          return;
        }
        result[studentId] = AttendanceRecord.fromDynamic(val, cId);
      });

      return result;
    } catch (e) {
      print('[FirestoreService] getClassAttendance error: $e');
      return {};
    }
  }

  /// Saves daily attendance records atomically for a class.
  Future<void> saveClassAttendance({
    required String schoolId,
    required String classId,
    required String dateString,
    required Map<String, dynamic> attendanceData,
  }) async {
    final cId = classId.isEmpty ? 'unassigned' : classId;
    final docRef = _db
        .collection('schools')
        .doc(schoolId)
        .collection('classes')
        .doc(cId)
        .collection('attendance')
        .doc(dateString);

    await docRef.set({
      ...attendanceData,
      'updatedAt': DateTime.now().toIso8601String(),
    }, SetOptions(merge: true));
  }

  /// Fetches school-wide attendance summary for oversight dashboards.
  Future<AttendanceSummary?> getSchoolSummary(String schoolId, String dateString) async {
    try {
      final docSnap = await _db
          .collection('schools')
          .doc(schoolId)
          .collection('attendance_summaries')
          .doc(dateString)
          .get();

      if (docSnap.exists && docSnap.data() != null) {
        return AttendanceSummary.fromMap(docSnap.data()!);
      }
      return null;
    } catch (e) {
      print('[FirestoreService] getSchoolSummary error: $e');
      return null;
    }
  }
}
