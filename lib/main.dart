import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Add Firestore dependency
import 'package:my_app/login/login_form.dart';
import 'package:my_app/register/caregivercompleteprofile.dart';
import 'package:my_app/register/doctorcompleteprofile.dart';
import 'package:my_app/register/patientcompleteprofile.dart';
import 'package:my_app/features/dashboard/widgets/caregiverdashboard_screen.dart';
import 'package:my_app/features/dashboard/widgets/doctordashboard_screen.dart';
import 'package:my_app/features/dashboard/widgets/patientdashboard_screen.dart';
import 'package:my_app/login/caregiverlogin_screen.dart';
import 'package:my_app/login/doctorlogin_screen.dart';
import 'package:my_app/login/patientlogin_screen.dart';
import 'package:my_app/patient_caregiver.dart';
import 'package:my_app/pemail.dart';
import 'package:my_app/pforgot.dart';
import 'package:my_app/register/caregiverregister_screen.dart';
import 'package:my_app/register/doctorregister_screen.dart';
import 'package:my_app/register/patientregister_screen.dart';
import 'package:my_app/theme.dart';
import 'package:my_app/welcome.dart';
import 'package:my_app/notification_service.dart';
import 'firebase_options.dart';

// Background message handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Background message: ${message.notification?.title}");
  await NotificationService.init();
}

/// Centralized route management
class AppRoutes {
  static const String welcome = '/';
  static const String patientCaregiver = '/patient_caregiver';
  static const String patientLogin = '/patientlogin';
  static const String patientRegister = '/patientregister';
  static const String doctorLogin = '/doctorlogin';
  static const String doctorRegister = '/doctorregister';
  static const String caregiverLogin = '/caregiverlogin';
  static const String caregiverRegister = '/caregiverregister';
  static const String patientCompleteProfile = '/patientcompleteprofile';
  static const String doctorCompleteProfile = "/doctorcompleteprofile";
  static const String caregiverCompleteProfile = "/caregivercompleteprofile";
  static const String patientDashboard = '/patientdashboard';
  static const String caregiverDashboard = '/caregiverdashboard';
  static const String doctorDashboard = '/doctordashboard';
  static const String forgotPassword = '/forgot';
  static const String emailVerification = '/email';
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Initialize Notification Service
    await NotificationService.init();

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    runApp(const MyApp());
  } catch (e) {
    print("Failed to initialize Firebase: $e");
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      navigatorKey: NotificationService.navigatorKey, // Add this line
      home: FutureBuilder(
        future: _checkUserStatus(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          } else if (snapshot.hasError) {
            return Scaffold(
              body: Center(child: Text('Error: ${snapshot.error}')),
            );
          } else {
            return snapshot.data ?? WelcomeScreen();
          }
        },
      ),
      routes: {
        AppRoutes.patientCaregiver: (context) => PatientCaregiverScreen(),
        AppRoutes.patientLogin: (context) => PatientLoginScreen1(),
        AppRoutes.patientRegister: (context) => PatientRegisterScreen(),
        AppRoutes.doctorLogin: (context) => DoctorLoginScreen(),
        AppRoutes.doctorRegister: (context) => DoctorRegisterScreen(),
        AppRoutes.caregiverLogin: (context) => CaregiverLoginScreen(),
        AppRoutes.caregiverRegister: (context) => CaregiverRegisterScreen(),
        AppRoutes.patientCompleteProfile: (context) =>
            PatientCompleteProfileScreen(),
        AppRoutes.doctorCompleteProfile: (context) =>
            DoctorCompleteProfileScreen(),
        AppRoutes.caregiverCompleteProfile: (context) =>
            CaregiverCompleteProfileScreen(),
        AppRoutes.patientDashboard: (context) => DashboardScreen(
            userEmail: FirebaseAuth.instance.currentUser?.email ?? 'Unknown'),
        AppRoutes.caregiverDashboard: (context) => CaregiverDashboardScreen(
            caregiverEmail:
                FirebaseAuth.instance.currentUser?.email ?? 'Unknown'),
        AppRoutes.doctorDashboard: (context) => DoctorDashboardScreen(
            userEmail: FirebaseAuth.instance.currentUser?.email ?? 'Unknown'),
        AppRoutes.forgotPassword: (context) => ForgotPasswordScreen(),
        AppRoutes.emailVerification: (context) => PEmailVerificationPage(),
      },
    );
  }

  Future<Widget?> _checkUserStatus() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      // If no user is logged in, show the WelcomeScreen
      return WelcomeScreen();
    } else {
      // Check which collection the user exists in (patients, doctors, or caregivers)
      try {
        final patientDoc = await FirebaseFirestore.instance
            .collection('patients')
            .doc(currentUser.uid)
            .get();
        if (patientDoc.exists) {
          return DashboardScreen(userEmail: currentUser.email ?? 'Unknown');
        }

        final doctorDoc = await FirebaseFirestore.instance
            .collection('doctors')
            .doc(currentUser.uid)
            .get();
        if (doctorDoc.exists) {
          return DoctorDashboardScreen(
              userEmail: currentUser.email ?? 'Unknown');
        }

        final caregiverDoc = await FirebaseFirestore.instance
            .collection('caregivers')
            .doc(currentUser.uid)
            .get();
        if (caregiverDoc.exists) {
          return CaregiverDashboardScreen(
              caregiverEmail: currentUser.email ?? 'Unknown');
        }

        // If the user doesn't exist in any collection, show the WelcomeScreen
        return WelcomeScreen();
      } catch (e) {
        print("Error fetching user role: $e");
        return WelcomeScreen();
      }
    }
  }
}
