import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:my_app/notification_service.dart';

class EventPlannerPage extends StatefulWidget {
  final String userEmail;

  EventPlannerPage({required this.userEmail});

  @override
  _EventPlannerPageState createState() => _EventPlannerPageState();
}

class _EventPlannerPageState extends State<EventPlannerPage> {
  TimeOfDay? _selectedTime;
  DateTime? _selectedDate;
  TextEditingController _eventNameController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _selectTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveEventToFirestore(
      String eventName, DateTime scheduledDateTime, String reminderId) async {
    try {
      await _firestore.collection('event_reminder').doc(reminderId).set({
        'email': widget.userEmail,
        'eventName': eventName, // Store event name explicitly
        'dateTime': scheduledDateTime.toIso8601String(),
        'type': 'event',
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Event saved successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save event: $e")),
      );
    }
  }

  void _scheduleEventReminder() async {
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please select date and time")),
      );
      return;
    }

    final scheduledDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    if (scheduledDateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Selected time is in the past")),
      );
      return;
    }

    String eventTitle = _eventNameController.text.isNotEmpty
        ? _eventNameController.text
        : "Upcoming Event";

    // Generate a unique reminderId
    String reminderId = _firestore.collection('event_reminder').doc().id;

    // Schedule notification
    NotificationService.scheduleNotification(
      scheduledDateTime.millisecondsSinceEpoch ~/ 1000,
      eventTitle,
      "Your event is scheduled at ${DateFormat('hh:mm a, MMM d').format(scheduledDateTime)}",
      scheduledDateTime,
      'event', // Type of reminder
      reminderId, // Unique reminder ID
      null, // Medication name (not needed for events)
      null, // Dosage (not needed for events)
    );

    // Save event to Firestore
    await _saveEventToFirestore(eventTitle, scheduledDateTime, reminderId);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Event reminder set successfully!")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Event Planner")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInputField("Event Name:", _eventNameController),
            SizedBox(height: 10),
            _buildDateTimeField("Event Date:", isTime: false),
            SizedBox(height: 10),
            _buildDateTimeField("Event Time:", isTime: true),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _scheduleEventReminder,
              child: Text("Set Event Reminder"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration:
          InputDecoration(labelText: label, border: OutlineInputBorder()),
    );
  }

  Widget _buildDateTimeField(String label, {required bool isTime}) {
    return GestureDetector(
      onTap: () => isTime ? _selectTime(context) : _selectDate(context),
      child: InputDecorator(
        decoration:
            InputDecoration(labelText: label, border: OutlineInputBorder()),
        child: Text(
          isTime
              ? (_selectedTime != null
                  ? _selectedTime!.format(context)
                  : "Select time")
              : (_selectedDate != null
                  ? DateFormat.yMMMd().format(_selectedDate!)
                  : "Select date"),
        ),
      ),
    );
  }
}
