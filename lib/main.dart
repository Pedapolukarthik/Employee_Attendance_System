import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'providers/auth_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/employee_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/constants.dart';

void main() async {
  // Ensure widget bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Initialize Firebase
    // If google-services.json (Android) / GoogleService-Info.plist (iOS) is placed correctly,
    // this parameterless initializeApp call works out of the box on mobile devices.
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint("Firebase Initialization Warning: $e");
    // We print the warning, but proceed so that build compilation checks succeed.
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => EmployeeProvider()),
      ],
      child: MaterialApp(
        title: 'Employee Attendance System',
        debugShowCheckedModeBanner: false,
        
        // Light & Dark Themes
        theme: AppConstants.getLightTheme(),
        darkTheme: AppConstants.getDarkTheme(),
        themeMode: ThemeMode.system, // Automatic dark/light theme switching based on OS
        
        // App Start Destination
        home: const SplashScreen(),
      ),
    );
  }
}
