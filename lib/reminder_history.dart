import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ReminderHistoryPage extends StatelessWidget {
  final String userEmail;

  const ReminderHistoryPage({Key? key, required this.userEmail})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminder History'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder<bool>(
              future: _hasAnyReminders(userEmail),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                // Check if both sections have no data
                if (snapshot.data == false) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No reminders found.',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }

                // Build sections normally if data exists
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSection(
                        'Medication Reminders', 'reminders', userEmail, true),
                    _buildSection(
                        'Event Reminders', 'event_reminder', userEmail, false),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Check if any reminders exist in both collections
  Future<bool> _hasAnyReminders(String userEmail) async {
    final medicationSnapshot = await FirebaseFirestore.instance
        .collection('reminders')
        .where('email', isEqualTo: userEmail)
        .get();

    final eventSnapshot = await FirebaseFirestore.instance
        .collection('event_reminder')
        .where('email', isEqualTo: userEmail)
        .get();

    return medicationSnapshot.docs.isNotEmpty || eventSnapshot.docs.isNotEmpty;
  }

  /// Builds reminder sections (unchanged from your original)
  Widget _buildSection(
      String title, String collection, String userEmail, bool isMedication) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection(collection)
          .where('email', isEqualTo: userEmail)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text('No $title found.',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          );
        }

        final reminders = snapshot.data!.docs;

        // Group reminders by date
        final Map<String, List<DocumentSnapshot>> groupedReminders = {};
        for (var reminder in reminders) {
          final data = reminder.data() as Map<String, dynamic>;
          final scheduledDateTime = data['dateTime'] as String;
          final date = DateFormat('yyyy-MM-dd')
              .format(DateTime.parse(scheduledDateTime));

          if (!groupedReminders.containsKey(date)) {
            groupedReminders[date] = [];
          }
          groupedReminders[date]!.add(reminder);
        }

        // Sort dates in descending order
        final sortedDates = groupedReminders.keys.toList()
          ..sort((a, b) => b.compareTo(a));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ...sortedDates.map((date) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      date,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  ...groupedReminders[date]!.map((reminder) {
                    final data = reminder.data() as Map<String, dynamic>;
                    final scheduledDateTime = data['dateTime'] as String;
                    final formattedTime = DateFormat('h:mm a')
                        .format(DateTime.parse(scheduledDateTime));

                    final bool isTaken = data['taken'] ?? false;
                    final Color textColor = isMedication
                        ? (isTaken ? Colors.green : Colors.red)
                        : Colors.black;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: ListTile(
                        title: Text(
                          isMedication
                              ? (data['medicationName'] ?? 'No Name')
                              : (data['eventName'] ?? 'No Event Name'),
                          style: TextStyle(
                              color: textColor, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isMedication) Text('Dosage: ${data['dosage']}'),
                            Text('Time: $formattedTime'),
                            if (isMedication)
                              Text('Taken: ${isTaken ? "Yes" : "No"}',
                                  style: TextStyle(color: textColor)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              );
            }).toList(),
          ],
        );
      },
    );
  }
}
