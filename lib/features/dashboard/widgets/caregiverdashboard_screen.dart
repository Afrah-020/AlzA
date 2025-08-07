import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_app/remainder.dart';
import 'package:my_app/login/caregiverlogin_screen.dart';
import 'package:my_app/memories.dart';
import 'package:my_app/patient_progress_page.dart';
import 'dashboard_card.dart';

class CaregiverDashboardScreen extends StatefulWidget {
  final String caregiverEmail;

  const CaregiverDashboardScreen({Key? key, required this.caregiverEmail})
      : super(key: key);

  @override
  State<CaregiverDashboardScreen> createState() =>
      _CaregiverDashboardScreenState();
}

class _CaregiverDashboardScreenState extends State<CaregiverDashboardScreen> {
  String? patientEmail;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPatientEmail();
  }

  /// Fetches the linked patient email based on caregiver email array field
  Future<void> fetchPatientEmail() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('patients')
          .where('caregiver', arrayContains: widget.caregiverEmail)
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() => patientEmail = snapshot.docs.first['email']);
      } else {
        setState(() => patientEmail = null);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching patient data: ${e.toString()}')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  /// Logs the caregiver out and returns to the login screen
  void _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => CaregiverLoginScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error logging out: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent, size: 20),
            tooltip: "Logout",
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    const Text(
                      'Caregiver Dashboard',
                      style: TextStyle(
                        fontFamily: 'Jacques Francois',
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                    Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (patientEmail != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      MemoriesPage(userEmail: patientEmail!),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'No patient linked to this caregiver.')),
                              );
                            }
                          },
                          child: const DashboardCard(
                            title: 'Memories',
                            icon: Icons.photo_album_outlined,
                            gradientColors: [
                              Color(0xFF4A90E2),
                              Color(0xFF50C9C3)
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      MainWidget(userEmail: patientEmail!)),
                            );
                          },
                          child: const DashboardCard(
                            title: 'Reminders/Events',
                            icon: Icons.event_note,
                            gradientColors: [
                              Color(0xFFF7B42C),
                              Color(0xFFF78E2C)
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: () {
                            if (patientEmail != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PatientProgressPage(
                                      userEmail: patientEmail!),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'No patient linked to this caregiver.')),
                              );
                            }
                          },
                          child: const DashboardCard(
                            title: 'Analysis',
                            icon: Icons.quiz_outlined,
                            gradientColors: [
                              Color(0xFF50C9C3),
                              Color(0xFF96DEDA)
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
