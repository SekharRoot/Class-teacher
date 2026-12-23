class ClassModel {
  final String id;
  final String classStandard;
  final String section;
  final String board;
  final String schoolId;

  ClassModel({
    required this.id,
    required this.classStandard,
    required this.section,
    this.board = 'General',
    required this.schoolId,
  });

  String get displayName => '$classStandard $section ($board)'.trim();

  factory ClassModel.fromMap(String id, Map<String, dynamic> data) {
    return ClassModel(
      id: id,
      classStandard: data['classStandard'] ?? (data['name'] ?? 'Class'),
      section: data['section'] ?? '',
      board: data['board'] ?? 'General',
      schoolId: data['schoolId'] ?? 'default_school',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'classStandard': classStandard,
      'section': section,
      'board': board,
      'schoolId': schoolId,
    };
  }
}
