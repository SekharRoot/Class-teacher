import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import '../models/student.dart';
import '../models/class_model.dart';
import '../models/attendance_record.dart';

class AttendanceProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ClassModel> _classes = [];
  String? _selectedClassId;
  DateTime _selectedDate = DateTime.now();

  List<Student> _classStudents = [];
  Map<String, String> _attendanceMap = {}; // studentId -> 'present' | 'absent' | 'leave'
  bool _isLoading = false;
  bool _isSaving = false;

  List<ClassModel> get classes => _classes;
  String? get selectedClassId => _selectedClassId;
  DateTime get selectedDate => _selectedDate;
  String get dateString => DateFormat('yyyy-MM-dd').format(_selectedDate);

  List<Student> get classStudents => _classStudents;
  Map<String, String> get attendanceMap => _attendanceMap;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  // Boarder statistics
  int get totalStudents => _classStudents.length;
  int get presentCount => _attendanceMap.values.where((s) => s == 'present').length;
  int get absentCount => _attendanceMap.values.where((s) => s == 'absent').length;
  int get leaveCount => _attendanceMap.values.where((s) => s == 'leave').length;
  int get markedCount => _attendanceMap.values.where((s) => s.isNotEmpty).length;

  int get attendanceRate =>
      totalStudents > 0 ? ((presentCount / totalStudents) * 100).round() : 0;

  Future<void> loadClasses(String schoolId, {List<String>? authorizedClassIds}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final all = await _firestoreService.getClasses(schoolId);
      if (authorizedClassIds != null && authorizedClassIds.isNotEmpty) {
        _classes = all.where((c) => authorizedClassIds.contains(c.id)).toList();
      } else {
        _classes = all;
      }
      if (_classes.isNotEmpty && _selectedClassId == null) {
        _selectedClassId = _classes.first.id;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectClass(String classId, String schoolId) {
    if (_selectedClassId != classId) {
      _selectedClassId = classId;
      loadClassRosterAndAttendance(schoolId);
    }
  }

  void selectDate(DateTime date, String schoolId) {
    _selectedDate = date;
    loadClassRosterAndAttendance(schoolId);
  }

  Future<void> loadClassRosterAndAttendance(String schoolId) async {
    if (_selectedClassId == null) return;
    _isLoading = true;
    notifyListeners();

    try {
      _classStudents = await _firestoreService.getStudentsByClass(schoolId, _selectedClassId!);
      final records = await _firestoreService.getClassAttendance(
        schoolId,
        _selectedClassId!,
        dateString,
      );

      _attendanceMap = {};
      records.forEach((sId, record) {
        _attendanceMap[sId] = record.status;
      });
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setStudentStatus(String studentId, String status) {
    _attendanceMap[studentId] = status;
    notifyListeners();
  }

  void markAll(String status) {
    for (final s in _classStudents) {
      _attendanceMap[s.id] = status;
    }
    notifyListeners();
  }

  Future<bool> saveAttendance(String schoolId) async {
    if (_selectedClassId == null) return false;
    _isSaving = true;
    notifyListeners();

    try {
      final payload = <String, dynamic>{};
      for (final s in _classStudents) {
        final status = _attendanceMap[s.id] ?? '';
        payload[s.id] = {
          'status': status,
          'classId': _selectedClassId,
          'boarderType': s.boarderType,
        };
      }

      await _firestoreService.saveClassAttendance(
        schoolId: schoolId,
        classId: _selectedClassId!,
        dateString: dateString,
        attendanceData: payload,
      );
      return true;
    } catch (e) {
      print('[AttendanceProvider] saveAttendance error: $e');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
