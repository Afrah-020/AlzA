import 'package:flutter/material.dart';
import 'login/caregiverlogin_screen.dart'; // Import your login page

class CEmailVerificationPage extends StatefulWidget {
  const CEmailVerificationPage({super.key});

  @override
  _EmailVerificationPageState createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<CEmailVerificationPage> {
  final TextEditingController _codeController = TextEditingController();

  void _verifyEmail() {
    // Simulate email verification (Add your backend logic here)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
          builder: (context) =>
              CaregiverLoginScreen()), // Navigate to login page
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Image.network(
                  'https://cdn.builder.io/api/v1/image/assets/TEMP/dd6434d9446f9df5833dfc1593672e33fbde2598afd1d9386fcbc17dc86c2735', // Replace with your logo URL
                  height: 100,
                ),
                const SizedBox(height: 20),

                // Title
                const Text(
                  "Verify Your Email",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                // Description
                const Text(
                  "We've sent a verification code to your email address: example@domain.com",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 20),

                // Email Icon
                const Icon(Icons.email_outlined, size: 50, color: Colors.grey),

                const SizedBox(height: 20),

                // Verification Code Input
                TextField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: "Enter 6-digit code",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    prefixIcon: const Icon(Icons.lock),
                  ),
                ),
                const SizedBox(height: 20),

                // Verify Button
                SizedBox(
                  child: ElevatedButton(
                    onPressed: _verifyEmail,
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

                // Resend & Update Email Links
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () {
                        // Resend code logic
                      },
                      child: const Text("Didn't get the code? Resend"),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    // Update email logic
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
