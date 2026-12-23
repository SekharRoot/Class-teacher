import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/attendance_provider.dart';
import '../../config/app_theme.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final attendance = Provider.of<AttendanceProvider>(context);
    final profile = auth.userProfile;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(auth.activeSchoolName),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () => auth.signOut(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await attendance.loadClassRosterAndAttendance(auth.activeSchoolId);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header
              Text(
                'Welcome, ${profile?.displayName ?? "Educator"}',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                profile?.role.replaceAll('_', ' ').toUpperCase() ?? 'STAFF',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 16),

              // KPI Summary Cards Grid
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      title: 'ATTENDANCE',
                      value: '${attendance.attendanceRate}%',
                      subtitle: '${attendance.presentCount} / ${attendance.totalStudents} Present',
                      icon: Icons.check_circle,
                      iconColor: isDark ? AppTheme.presentDark : AppTheme.presentLight,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      title: 'ABSENTEES',
                      value: '${attendance.absentCount}',
                      subtitle: '${attendance.leaveCount} On Leave',
                      icon: Icons.cancel,
                      iconColor: isDark ? AppTheme.absentDark : AppTheme.absentLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      title: 'ACTIVE CLASS',
                      value: attendance.classes.firstWhere(
                        (c) => c.id == attendance.selectedClassId,
                        orElse: () => attendance.classes.isNotEmpty
                            ? attendance.classes.first
                            : null as dynamic,
                      )?.displayName ?? 'None',
                      subtitle: '${attendance.totalStudents} Enrolled',
                      icon: Icons.school,
                      iconColor: AppTheme.primaryAmber,
                      isSmallText: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Class Quick Selector
              const Text(
                'Assigned Classes',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (attendance.classes.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No classes currently assigned to this account.'),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: attendance.classes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final cls = attendance.classes[index];
                    final isSelected = cls.id == attendance.selectedClassId;

                    return Card(
                      color: isSelected
                          ? (isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9))
                          : null,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isSelected
                              ? AppTheme.primaryAmber
                              : (isDark ? Colors.grey[800] : Colors.grey[200]),
                          child: Icon(
                            Icons.class_,
                            color: isSelected ? Colors.white : Colors.grey[600],
                          ),
                        ),
                        title: Text(
                          cls.displayName,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check, color: AppTheme.primaryAmber)
                            : const Icon(Icons.chevron_right),
                        onTap: () {
                          attendance.selectClass(cls.id, auth.activeSchoolId);
                        },
                      ),
                    );
                  },
                ),

              // MANDATORY RULE: Bottom Spacing Buffer (120px–160px)
              const SizedBox(height: 140),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    bool isSmallText = false,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: Colors.grey,
                  ),
                ),
                Icon(icon, color: iconColor, size: 20),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isSmallText ? 16 : 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
