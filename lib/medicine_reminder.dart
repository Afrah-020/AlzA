import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_app/notification_service.dart';

class MedicationReminderPage extends StatefulWidget {
  final String userEmail;

  MedicationReminderPage({required this.userEmail});

  @override
  _MedicationReminderPageState createState() => _MedicationReminderPageState();
}

class _MedicationReminderPageState extends State<MedicationReminderPage> {
  TimeOfDay? _selectedTime;
  String? _selectedFrequency;
  TextEditingController _medicationNameController = TextEditingController();
  TextEditingController _dosageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    NotificationService.init();
  }

  void _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _saveMedicationReminderToFirestore(
    String medicationName,
    String dosage,
    String frequency,
    DateTime scheduledTime,
    String reminderId,
  ) async {
    try {
      await FirebaseFirestore.instance
          .collection('reminders')
          .doc(reminderId)
          .set({
        'email': widget.userEmail,
        'medicationName': medicationName,
        'dosage': dosage,
        'frequency': frequency,
        'dateTime': scheduledTime.toIso8601String(),
        'type': 'medicine',
        'taken': false, // New parameter added here
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Medication reminder saved successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save reminder: $e")),
      );
    }
  }

  void _setReminder() {
    if (_selectedTime == null ||
        _medicationNameController.text.isEmpty ||
        _dosageController.text.isEmpty ||
        _selectedFrequency == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill all fields!")),
      );
      return;
    }

    DateTime now = DateTime.now();
    DateTime scheduledTime = DateTime(
      now.year,
      now.month,
      now.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(Duration(days: 1));
    }

    String medicationName = _medicationNameController.text;
    String dosage = _dosageController.text;

    // Generate a unique reminderId
    String reminderId =
        FirebaseFirestore.instance.collection('reminders').doc().id;

    // Schedule notification
    NotificationService.scheduleNotification(
      scheduledTime.millisecondsSinceEpoch ~/ 1000,
      "Medication Reminder",
      "Time to take $medicationName ($dosage)!",
      scheduledTime,
      'medicine', // Type of reminder
      reminderId, // Unique reminder ID
      medicationName, // Medication name
      dosage, // Dosage
    );

    // Save reminder to Firestore
    _saveMedicationReminderToFirestore(
      medicationName,
      dosage,
      _selectedFrequency!,
      scheduledTime,
      reminderId,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text("Reminder set for ${_selectedTime!.format(context)}")),
    );

    Future.delayed(Duration(seconds: 2), () {
      Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Medication Reminder")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInputField("Medication Name", _medicationNameController),
            SizedBox(height: 10),
            _buildInputField("Dosage", _dosageController),
            SizedBox(height: 10),
            _buildTimeField("Time"),
            SizedBox(height: 10),
            _buildDropdownField("Frequency"),
            SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed: _setReminder,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16, horizontal: 40),
                ),
                child: Text("Set Reminder"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _buildTimeField(String label) {
    return GestureDetector(
      onTap: () => _selectTime(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        child: Text(
          _selectedTime != null
              ? _selectedTime!.format(context)
              : "Select time",
        ),
      ),
    );
  }

  Widget _buildDropdownField(String label) {
    return DropdownButtonFormField<String>(
      value: _selectedFrequency,
      items: ["Daily", "Weekly", "Monthly"]
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (value) {
        setState(() {
          _selectedFrequency = value;
        });
      },
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
    );
  }
}
