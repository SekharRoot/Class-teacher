import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/attendance_provider.dart';
import '../../config/app_theme.dart';
import '../../models/student.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final attendance = Provider.of<AttendanceProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Sheet'),
        actions: [
          // Date Selector Button
          TextButton.icon(
            icon: const Icon(Icons.calendar_today, size: 16),
            label: Text(
              DateFormat('dd MMM yyyy').format(attendance.selectedDate),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: attendance.selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                attendance.selectDate(picked, auth.activeSchoolId);
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Class Dropdown Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
            child: Row(
              children: [
                const Icon(Icons.school, size: 20, color: AppTheme.primaryAmber),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: attendance.selectedClassId,
                      hint: const Text('Select Class'),
                      items: attendance.classes.map((c) {
                        return DropdownMenuItem<String>(
                          value: c.id,
                          child: Text(
                            c.displayName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          attendance.selectClass(val, auth.activeSchoolId);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Quick Mark All Buttons & Live Metrics
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => attendance.markAll('present'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? AppTheme.presentDark : AppTheme.presentLight,
                    ),
                    child: const Text('All Present'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => attendance.markAll('absent'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? AppTheme.absentDark : AppTheme.absentLight,
                    ),
                    child: const Text('All Absent'),
                  ),
                ),
              ],
            ),
          ),

          // Student Roster List
          Expanded(
            child: attendance.isLoading
                ? const Center(child: CircularProgressIndicator())
                : attendance.classStudents.isEmpty
                    ? const Center(
                        child: Text('No active students found in this class roster.'),
                      )
                    : ListView.builder(
                        itemCount: attendance.classStudents.length + 1, // +1 for bottom buffer
                        itemBuilder: (context, index) {
                          if (index == attendance.classStudents.length) {
                            // MANDATORY RULE: Bottom Spacing Buffer (120px–160px)
                            return const SizedBox(height: 140);
                          }

                          final student = attendance.classStudents[index];
                          final status = attendance.attendanceMap[student.id] ?? '';

                          return _buildStudentAttendanceTile(
                            context: context,
                            student: student,
                            status: status,
                            onStatusChanged: (newStatus) {
                              attendance.setStudentStatus(student.id, newStatus);
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: attendance.isSaving
            ? null
            : () async {
                final success = await attendance.saveAttendance(auth.activeSchoolId);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Attendance synced successfully!'
                            : 'Failed to sync attendance.',
                      ),
                      backgroundColor: success ? AppTheme.presentLight : Colors.red,
                    ),
                  );
                }
              },
        backgroundColor: AppTheme.primaryAmber,
        icon: attendance.isSaving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : const Icon(Icons.cloud_upload, color: Colors.white),
        label: Text(
          attendance.isSaving ? 'Saving...' : 'Sync to Cloud',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildStudentAttendanceTile({
    required BuildContext context,
    required Student student,
    required String status,
    required ValueChanged<String> onStatusChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            // Roll Number Badge
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                student.rollNumber.isNotEmpty ? student.rollNumber : '-',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            const SizedBox(width: 12),

            // Student Name & Boarder Type
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.fullName,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    student.boarderType,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            // Segmented P / A / L Buttons
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatusButton(
                  label: 'P',
                  isSelected: status == 'present',
                  activeColor: isDark ? AppTheme.presentDark : AppTheme.presentLight,
                  onTap: () => onStatusChanged('present'),
                ),
                const SizedBox(width: 4),
                _buildStatusButton(
                  label: 'A',
                  isSelected: status == 'absent',
                  activeColor: isDark ? AppTheme.absentDark : AppTheme.absentLight,
                  onTap: () => onStatusChanged('absent'),
                ),
                const SizedBox(width: 4),
                _buildStatusButton(
                  label: 'L',
                  isSelected: status == 'leave',
                  activeColor: isDark ? AppTheme.leaveDark : AppTheme.leaveLight,
                  onTap: () => onStatusChanged('leave'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButton({
    required String label,
    required bool isSelected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? activeColor : Colors.grey.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : null,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
