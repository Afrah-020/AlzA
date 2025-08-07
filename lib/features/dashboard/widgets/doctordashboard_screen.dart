import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'add_patinet_service.dart';
import 'dashboard_card.dart';
import 'patient_progress.dart';
import 'package:my_app/login/doctorlogin_screen.dart';

class DoctorDashboardScreen extends StatelessWidget {
  final String userEmail;

  const DoctorDashboardScreen({Key? key, required this.userEmail})
      : super(key: key);

  void _showAddPatientDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddPatientDialog(),
    );
  }

  void _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DoctorLoginScreen()),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  image: const DecorationImage(
                    image: NetworkImage(
                      'https://cdn.builder.io/api/v1/image/assets/TEMP/dd6434d9446f9df5833dfc1593672e33fbde2598afd1d9386fcbc17dc86c2735',
                    ),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Doctor Dashboard',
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
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            PatientProgressPage(userEmail: userEmail),
                      ),
                    ),
                    child: const DashboardCard(
                      title: 'Analysis',
                      icon: Icons.analytics_outlined,
                      gradientColors: [Color(0xFF7F7FD5), Color(0xFF86A8E7)],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => _showAddPatientDialog(context),
                    child: const DashboardCard(
                      title: 'Add Patient',
                      icon: Icons.person_add,
                      gradientColors: [Color(0xFF7FB5E9), Color(0xFF9BB7D4)],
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

class AddPatientDialog extends StatefulWidget {
  const AddPatientDialog({Key? key}) : super(key: key);

  @override
  _AddPatientDialogState createState() => _AddPatientDialogState();
}

class _AddPatientDialogState extends State<AddPatientDialog> {
  TextEditingController emailController = TextEditingController();
  String errorMessage = "";

  // Corrected email regex pattern
  final emailRegex =
      RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$');

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Patient', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: emailController,
            decoration: InputDecoration(
              hintText: 'Enter Patient Email',
              border: const OutlineInputBorder(),
              errorText: errorMessage.isNotEmpty ? errorMessage : null,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () async {
            String email = emailController.text;
            if (emailRegex.hasMatch(email)) {
              try {
                await AddPatientService().addPatientEmail(email);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Patient added successfully!")),
                );
                Navigator.pop(context);
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error: $e")),
                );
              }
            } else {
              setState(() {
                errorMessage = "Please enter a valid email address.";
              });
            }
          },
          child: const Text("Add Patient"),
        ),
      ],
    );
  }
}
