import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_app/remainder.dart';
import 'dashboard_card.dart';
import 'package:my_app/chat_screen.dart';
import 'package:my_app/taketest.dart';
import 'package:my_app/memories.dart';
import 'package:my_app/login/patientlogin_screen.dart';
import 'package:my_app/add_caregiver_service.dart';

class DashboardScreen extends StatelessWidget {
  final String userEmail;

  const DashboardScreen({Key? key, required this.userEmail}) : super(key: key);

  void _showAddCaregiverDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AddCaregiverDialog(),
    );
  }

  void _logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => PatientLoginScreen1()),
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
        automaticallyImplyLeading: false,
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
              const SizedBox(height: 30),
              Column(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                MemoriesPage(userEmail: userEmail))),
                    child: const DashboardCard(
                      title: 'Memories',
                      icon: Icons.photo_album_outlined,
                      gradientColors: [Color(0xFF4A90E2), Color(0xFF50C9C3)],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MainWidget(userEmail: userEmail),
                      ),
                    ),
                    child: const DashboardCard(
                      title: 'Reminders/Events',
                      icon: Icons.event_note,
                      gradientColors: [Color(0xFFF7B42C), Color(0xFFF78E2C)],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                TestPage(userEmail: userEmail))),
                    child: const DashboardCard(
                      title: 'Take Test',
                      icon: Icons.quiz_outlined,
                      gradientColors: [Color(0xFF50C9C3), Color(0xFF96DEDA)],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => ChatWithAIPage())),
                    child: const DashboardCard(
                      title: 'Chat with AlzA',
                      icon: Icons.chat_bubble_outline,
                      gradientColors: [Color(0xFF7F7FD5), Color(0xFF86A8E7)],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => _showAddCaregiverDialog(context),
                child: const DashboardCard(
                  title: 'Add Caregiver',
                  icon: Icons.person_add,
                  gradientColors: [Color(0xFF7FB5E9), Color(0xFF9BB7D4)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddCaregiverDialog extends StatefulWidget {
  const AddCaregiverDialog({Key? key}) : super(key: key);

  @override
  _AddCaregiverDialogState createState() => _AddCaregiverDialogState();
}

class _AddCaregiverDialogState extends State<AddCaregiverDialog> {
  TextEditingController emailController = TextEditingController();
  String errorMessage = "";

  final emailRegex =
      RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,4}$');

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Caregiver', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: emailController,
            decoration: InputDecoration(
              hintText: 'Enter Caregiver Email',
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
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Caregiver added successfully!")),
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
          child: const Text("Add Caregiver"),
        ),
      ],
    );
  }
}
