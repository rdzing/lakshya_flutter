import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_ll_up/supabase_config.dart';
import 'package:flutter_ll_up/providers/auth_provider.dart';
import 'package:flutter_ll_up/screens/role_selection_screen.dart';
import 'package:flutter_ll_up/screens/admin_login_screen.dart';
import 'package:flutter_ll_up/screens/teacher_login_screen.dart';
import 'package:flutter_ll_up/screens/api_management_login_screen.dart';
import 'package:flutter_ll_up/screens/admin_dashboard_screen.dart';
import 'package:flutter_ll_up/screens/teacher_dashboard_screen.dart';
import 'package:flutter_ll_up/screens/api_management_dashboard_screen.dart';
import 'package:flutter_ll_up/screens/teacher_assessment_list_screen.dart';
import 'package:flutter_ll_up/screens/question_paper_management_screen.dart';
import 'package:flutter_ll_up/screens/assessment_report_screen.dart';
import 'package:flutter_ll_up/services/api_management_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initializeSupabase();
  
  // Initialize API management service
  await ApiManagementService().initializeApiConfigurations();
  
  runApp(
    ChangeNotifierProvider(
      create: (context) => AuthProvider()..initializeAuth(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lakshya Leap',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        primaryColor: Colors.lightBlueAccent,
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: Colors.blue,
        ).copyWith(secondary: Colors.orangeAccent, surface: Colors.white),
        scaffoldBackgroundColor: Colors.lightBlue[50],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.lightBlueAccent,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        buttonTheme: ButtonThemeData(
          buttonColor: Colors.orangeAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textTheme: ButtonTextTheme.primary,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orangeAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          ),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontSize: 72.0,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
          titleLarge: TextStyle(
            fontSize: 36.0,
            fontStyle: FontStyle.italic,
            color: Colors.deepPurpleAccent,
          ),
          bodyMedium: TextStyle(
            fontSize: 14.0,
            fontFamily: 'Hind',
            color: Colors.black87,
          ),
          titleMedium: TextStyle(
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
          bodyLarge: TextStyle(fontSize: 16.0, color: Colors.black87),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const RoleSelectionScreen(),
        '/admin_login': (context) => const AdminLoginScreen(),
        '/teacher_login': (context) => const TeacherLoginScreen(),
        '/api_management_login': (context) => const ApiManagementLoginScreen(),
        '/admin_dashboard': (context) => const AdminDashboardScreen(),
        '/teacher_dashboard': (context) => const TeacherDashboardScreen(),
        '/api_management_dashboard': (context) => const ApiManagementDashboardScreen(),
        '/teacher_assessments': (context) => const TeacherAssessmentListScreen(),
        '/question_paper_management': (context) => const QuestionPaperManagementScreen(),
        '/assessment_report': (context) => const AssessmentReportScreen(),
      },
    );
  }
}
