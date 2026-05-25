import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/attendance_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/stats_card.dart';
import '../../widgets/attendance_chart.dart';
import 'attendance_screen.dart';
import 'attendance_history_screen.dart';
import 'profile_screen.dart';

class EmployeeHomeScreen extends StatefulWidget {
  const EmployeeHomeScreen({Key? key}) : super(key: key);

  @override
  State<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends State<EmployeeHomeScreen> {
  int _currentIndex = 0;

  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const EmployeeDashboardTab(),
      const AttendanceHistoryScreen(),
      const ProfileScreen(),
    ];
    
    // Initial fetch of attendance data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.currentEmployee != null) {
        Provider.of<AttendanceProvider>(context, listen: false)
            .loadDashboardData(auth.currentEmployee!.employeeId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: isDark ? AppConstants.darkCard : Colors.white,
          selectedItemColor: AppConstants.accentColor,
          unselectedItemColor: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
          selectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 11),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_toggle_off_rounded),
              activeIcon: Icon(Icons.history_rounded),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// Separate Tab 0: Dashboard Content
class EmployeeDashboardTab extends StatelessWidget {
  const EmployeeDashboardTab({Key? key}) : super(key: key);

  Future<void> _handleRefresh(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.currentEmployee != null) {
      await Provider.of<AttendanceProvider>(context, listen: false)
          .loadDashboardData(auth.currentEmployee!.employeeId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final auth = Provider.of<AuthProvider>(context);
    final attendance = Provider.of<AttendanceProvider>(context);
    
    final employee = auth.currentEmployee;
    final today = attendance.todayAttendance;

    String dateStr = DateFormat('EEEE, d MMMM').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppConstants.accentGradient,
              ),
              child: Center(
                child: Text(
                  employee != null && employee.name.isNotEmpty 
                      ? employee.name[0].toUpperCase() 
                      : 'E',
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello, ${employee?.name.split(" ").first ?? "Employee"} 👋',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  employee?.department ?? 'General',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _handleRefresh(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _handleRefresh(context),
        color: AppConstants.accentColor,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Text
              Text(
                dateStr,
                style: GoogleFonts.outfit(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 12),
              
              // Welcome / Status Card
              Container(
                decoration: BoxDecoration(
                  gradient: AppConstants.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              today == null 
                                  ? 'Not Checked In Yet' 
                                  : (today.checkOut == null 
                                      ? 'Working Productively' 
                                      : 'Duty Completed Today'),
                              style: GoogleFonts.outfit(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              today == null 
                                  ? 'Don\'t forget to mark your check-in for today\'s attendance.' 
                                  : (today.checkOut == null 
                                      ? 'Remember to check out when you complete your hours.' 
                                      : 'Your daily check-in & check-out times are logged successfully.'),
                              style: GoogleFonts.inter(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => const AttendanceScreen()),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppConstants.accentColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                today == null 
                                    ? 'Check In Now' 
                                    : (today.checkOut == null ? 'Check Out Now' : 'View Punch Details'),
                                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        today == null
                            ? Icons.logout_rounded
                            : (today.checkOut == null ? Icons.alarm_on_rounded : Icons.task_alt_rounded),
                        color: Colors.white.withOpacity(0.15),
                        size: 90,
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Statistics Section Header
              Text(
                'Monthly Statistics',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Stats Row
              Row(
                children: [
                  Expanded(
                    child: StatsCard(
                      title: 'Attendance Rate',
                      value: '${attendance.monthlyAttendancePercentage.toStringAsFixed(1)}%',
                      icon: Icons.percent_rounded,
                      iconColor: AppConstants.accentColor,
                      subtitle: 'Current Month',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatsCard(
                      title: 'Presents Logged',
                      value: '${attendance.attendanceHistory.where((a) => a.status == 'Present' && a.checkIn.month == DateTime.now().month && a.checkIn.year == DateTime.now().year).length} Days',
                      icon: Icons.calendar_month_rounded,
                      iconColor: Colors.blueAccent,
                      subtitle: DateFormat('MMMM').format(DateTime.now()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Attendance Graph Chart
              if (attendance.attendanceHistory.isNotEmpty) ...[
                AttendanceChart(attendanceList: attendance.attendanceHistory),
                const SizedBox(height: 24),
              ] else if (attendance.isLoading) ...[
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: CircularProgressIndicator(color: AppConstants.accentColor),
                  ),
                )
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark ? AppConstants.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.bar_chart_rounded, color: Colors.grey.shade400, size: 40),
                        const SizedBox(height: 8),
                        Text(
                          'No attendance data found to load chart.',
                          style: GoogleFonts.inter(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ],
          ),
        ),
      ),
    );
  }
}
