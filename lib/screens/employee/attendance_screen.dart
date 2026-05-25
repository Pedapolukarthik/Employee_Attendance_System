import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/attendance_provider.dart';
import '../../utils/constants.dart';


class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({Key? key}) : super(key: key);

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late Timer _timer;
  String _timeString = '';
  String _dateString = '';

  @override
  void initState() {
    super.initState();
    _timeString = DateFormat('hh:mm:ss a').format(DateTime.now());
    _dateString = DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) => _updateTime());
    
    // Refresh check-in status
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.currentEmployee != null) {
        Provider.of<AttendanceProvider>(context, listen: false)
            .loadTodayAttendance(auth.currentEmployee!.employeeId);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _updateTime() {
    if (!mounted) return;
    setState(() {
      _timeString = DateFormat('hh:mm:ss a').format(DateTime.now());
      _dateString = DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now());
    });
  }

  Future<void> _handleAttendanceAction() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final attendance = Provider.of<AttendanceProvider>(context, listen: false);
    final employee = auth.currentEmployee;

    if (employee == null) {
      AppConstants.showSnackBar(context, 'Authentication profile mismatch.', isError: true);
      return;
    }

    if (attendance.todayAttendance == null) {
      // Perform check-in
      bool success = await attendance.checkIn(employee.employeeId, employee.name);
      if (success && mounted) {
        AppConstants.showSnackBar(context, 'Successfully Checked In!');
      } else if (mounted) {
        AppConstants.showSnackBar(
            context, attendance.errorMessage ?? 'Check-in failed.',
            isError: true);
      }
    } else if (attendance.todayAttendance!.checkOut == null) {
      // Perform check-out
      bool success = await attendance.checkOut();
      if (success && mounted) {
        AppConstants.showSnackBar(context, 'Successfully Checked Out! Good job today.');
      } else if (mounted) {
        AppConstants.showSnackBar(
            context, attendance.errorMessage ?? 'Check-out failed.',
            isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final auth = Provider.of<AuthProvider>(context);
    final attendance = Provider.of<AttendanceProvider>(context);
    
    final today = attendance.todayAttendance;

    return Scaffold(
      backgroundColor: isDark ? AppConstants.darkBg : AppConstants.lightBg,
      appBar: AppBar(
        title: const Text('Mark Attendance'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Digital Clock Section
              Column(
                children: [
                  const SizedBox(height: 12),
                  Text(
                    _dateString,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _timeString,
                    style: GoogleFonts.outfit(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      color: isDark ? Colors.white : AppConstants.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.location_on_rounded, color: AppConstants.accentColor, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'Inside Office Range',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppConstants.accentColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Interactive Dial Panel Button
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Ring container
                      GestureDetector(
                        onTap: attendance.isLoading || (today != null && today.checkOut != null)
                            ? null
                            : _handleAttendanceAction,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: today == null
                                ? AppConstants.accentColor.withOpacity(0.1)
                                : (today.checkOut == null
                                    ? AppConstants.warningColor.withOpacity(0.1)
                                    : Colors.blue.withOpacity(0.1)),
                            border: Border.all(
                              color: today == null
                                  ? AppConstants.accentColor
                                  : (today.checkOut == null
                                      ? AppConstants.warningColor
                                      : Colors.blue),
                              width: 6,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (today == null
                                        ? AppConstants.accentColor
                                        : (today.checkOut == null
                                            ? AppConstants.warningColor
                                            : Colors.blue))
                                    .withOpacity(0.2),
                                blurRadius: 30,
                                spreadRadius: 5,
                              )
                            ],
                          ),
                          child: Center(
                            child: attendance.isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        today == null
                                            ? Icons.fingerprint_rounded
                                            : (today.checkOut == null
                                                ? Icons.alarm_off_rounded
                                                : Icons.check_circle_rounded),
                                        size: 64,
                                        color: today == null
                                            ? AppConstants.accentColor
                                            : (today.checkOut == null
                                                ? AppConstants.warningColor
                                                : Colors.blue),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        today == null
                                            ? 'CHECK IN'
                                            : (today.checkOut == null
                                                ? 'CHECK OUT'
                                                : 'COMPLETED'),
                                        style: GoogleFonts.outfit(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.0,
                                          color: today == null
                                              ? AppConstants.accentColor
                                              : (today.checkOut == null
                                                  ? AppConstants.warningColor
                                                  : Colors.blue),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        today == null
                            ? 'Press to record today\'s entry time'
                            : (today.checkOut == null
                                ? 'Press to record today\'s exit time'
                                : 'You have completed your shift for today!'),
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Summary Info Sheet
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppConstants.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? Colors.white10 : Colors.black.withOpacity(0.04),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Icon(Icons.login_rounded, color: AppConstants.accentColor, size: 24),
                          const SizedBox(height: 6),
                          Text(
                            'Check In',
                            style: GoogleFonts.inter(
                              color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            today != null
                                ? DateFormat('hh:mm a').format(today.checkIn)
                                : '--:--',
                            style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 50,
                      color: isDark ? Colors.white10 : Colors.black12,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Icon(Icons.logout_rounded, color: AppConstants.warningColor, size: 24),
                          const SizedBox(height: 6),
                          Text(
                            'Check Out',
                            style: GoogleFonts.inter(
                              color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            today?.checkOut != null
                                ? DateFormat('hh:mm a').format(today!.checkOut!)
                                : '--:--',
                            style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
