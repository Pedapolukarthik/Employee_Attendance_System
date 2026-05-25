import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/attendance.dart';
import '../utils/constants.dart';

class AttendanceCard extends StatelessWidget {
  final Attendance attendance;

  const AttendanceCard({
    Key? key,
    required this.attendance,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Formatting times
    String checkInTime = DateFormat('hh:mm a').format(attendance.checkIn);
    String checkOutTime = attendance.checkOut != null
        ? DateFormat('hh:mm a').format(attendance.checkOut!)
        : '--:--';

    // Calculate total hours worked
    String duration = 'Active';
    if (attendance.checkOut != null) {
      final diff = attendance.checkOut!.difference(attendance.checkIn);
      final hours = diff.inHours;
      final minutes = diff.inMinutes.remainder(60);
      duration = '${hours}h ${minutes}m';
    }

    // Status colors
    final bool isPresent = attendance.status == 'Present';
    final Color statusColor = isPresent ? AppConstants.accentColor : AppConstants.dangerColor;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.03),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Calendar icon / Date display
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: (isPresent ? AppConstants.accentColor : AppConstants.dangerColor).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat('MMM').format(attendance.checkIn).toUpperCase(),
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                  Text(
                    DateFormat('dd').format(attendance.checkIn),
                    style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            
            // Check In & Check Out details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('EEEE').format(attendance.checkIn),
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          attendance.status,
                          style: GoogleFonts.inter(
                            color: statusColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Check In',
                            style: GoogleFonts.inter(
                              color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            checkInTime,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Check Out',
                            style: GoogleFonts.inter(
                              color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            checkOutTime,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Duration',
                            style: GoogleFonts.inter(
                              color: isDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            duration,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: attendance.checkOut == null && isPresent
                                  ? AppConstants.warningColor
                                  : (isDark ? AppConstants.darkTextPrimary : AppConstants.lightTextPrimary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
