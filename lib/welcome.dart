import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480),
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(13, 80, 13, 50),
            child: Column(
              children: [
                // Circular Image Container
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                    image: const DecorationImage(
                      image: NetworkImage(
                        'https://cdn.builder.io/api/v1/image/assets/TEMP/6b48f283a87b44cc4508c2e8393bb016c93e0047806851e194a01a6e5266349c?placeholderIfAbsent=true&apiKey=e082d3d77b554083ac5618523b559966',
                      ), // Replace with your given image URL
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                // Welcome Text
                Text(
                  'Welcome to AlzA',
                  style: TextStyle(
                    fontFamily: 'Jacques Francois',
                    fontSize: 28,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                // Subtitle Text
                Text(
                  'Your personalized assistant for memory and health.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 50),
                // "Get Started" Button
                ElevatedButton(
                  onPressed: () {
                    // Navigate to Login page
                    Navigator.pushReplacementNamed(
                        context, '/patient_caregiver');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8298D8),
                    minimumSize: const Size(200, 50),
                    elevation: 5,
                    shadowColor: Colors.black.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Get Started',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
