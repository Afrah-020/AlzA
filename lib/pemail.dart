import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'login/patientlogin_screen.dart';

class PEmailVerificationPage extends StatefulWidget {
  const PEmailVerificationPage({super.key});

  @override
  _EmailVerificationPageState createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<PEmailVerificationPage> {
  final TextEditingController _codeController = TextEditingController();
  User? currentUser;

  @override
  void initState() {
    super.initState();
    currentUser = FirebaseAuth.instance.currentUser;
    // Moving this check to after super.initState() to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No user is logged in.')),
        );
      } else {
        sendVerificationEmail();
      }
    });
  }

  Future<void> sendVerificationEmail() async {
    try {
      await currentUser?.sendEmailVerification();
      if (mounted) {
        // Check if widget is still mounted
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verification email sent.')),
        );
      }
    } catch (e) {
      if (mounted) {
        // Check if widget is still mounted
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending email: $e')),
        );
      }
    }
  }

  Future<void> checkVerificationStatus() async {
    await currentUser?.reload();
    if (currentUser?.emailVerified ?? false) {
      if (mounted) {
        // Check if widget is still mounted
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => PatientLoginScreen1()),
        );
      }
    } else {
      if (mounted) {
        // Check if widget is still mounted
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email not verified yet.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('No user is logged in.')),
      );
    }

    // Safely handle the email display with null check and default value
    final userEmail = currentUser?.email ?? 'your email';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.network(
                  'https://cdn.builder.io/api/v1/image/assets/TEMP/dd6434d9446f9df5833dfc1593672e33fbde2598afd1d9386fcbc17dc86c2735',
                  height: 100,
                ),
                const SizedBox(height: 20),
                const Text(
                  "Verify Your Email",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  "We've sent a verification email to: $userEmail",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 20),
                const Icon(Icons.email_outlined, size: 50, color: Colors.grey),
                const SizedBox(height: 20),
                SizedBox(
                  child: ElevatedButton(
                    onPressed: checkVerificationStatus,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 50, vertical: 12),
                    ),
                    child: const Text("Verify Email",
                        style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: sendVerificationEmail,
                  child: const Text("Didn't get the email? Resend"),
                ),
                TextButton(
                  onPressed: () {
                    // Logic to update email goes here
                  },
                  child: const Text("Wrong email? Update it here"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
