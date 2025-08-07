import 'package:flutter/material.dart';
import 'medicine_reminder.dart'; // Import Medication Reminder Page
import 'event_planner.dart'; // Import Event Planner Page
import 'reminder_history.dart'; // Import Reminder History Page

// Main Widget with Buttons
class MainWidget extends StatelessWidget {
  final String userEmail;

  const MainWidget({Key? key, required this.userEmail}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Reminders'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back), // Back button icon
            onPressed: () {
              Navigator.pop(context); // Navigate back to the previous page
            },
          ),
        ),
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Breadcrumb(),
                const SizedBox(height: 30),
                // Button for Medicine Reminder
                _ReminderButton(
                  title: 'Medication Reminder',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MedicationReminderPage(
                            userEmail: userEmail), // Pass userEmail
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                // Button for Event Planner Reminder
                _ReminderButton(
                  title: 'Event/Activity Planner',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EventPlannerPage(
                            userEmail: userEmail), // Pass userEmail
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                // Button for Reminder History
                _ReminderButton(
                  title: 'Reminder History',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReminderHistoryPage(
                            userEmail: userEmail), // Pass userEmail
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Breadcrumb Widget (with navigation style)
class Breadcrumb extends StatelessWidget {
  const Breadcrumb({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.network(
          'https://cdn.builder.io/api/v1/image/assets/TEMP/b2f0602e440599700bc3f484a26d396b8495c93a2d42135491e9141f5d74609c?placeholderIfAbsent=true&apiKey=e082d3d77b554083ac5618523b559966',
          width: 120,
          height: 120,
        ),
        const SizedBox(width: 10),
      ],
    );
  }
}

// Button for Reminders
class _ReminderButton extends StatelessWidget {
  final String title;
  final VoidCallback onPressed;

  const _ReminderButton({required this.title, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200, // Fixed width
      height: 120, // Fixed height
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFFC9D1E9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            spreadRadius: 4,
            blurRadius: 4,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: TextButton(
        onPressed: onPressed,
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Jacques Francois',
            fontSize: 18,
            fontWeight: FontWeight.w400,
            color: Colors.black,
          ),
        ),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: MainWidget(
        userEmail: 'user@example.com'), // Replace with actual user email
  ));
}
