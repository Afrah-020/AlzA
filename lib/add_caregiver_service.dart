import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddCaregiverService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Adds a patient's email in the doctor's 'add_patient' subcollection
  Future<void> addPatientEmail(String email) async {
    final User? patient = _auth.currentUser;

    if (patient == null) {
      throw Exception("Patient not logged in.");
    }

    try {
      // Reference to doctor's document
      final patientRef = _firestore.collection('patients').doc(patient.uid);

      // Update the 'patients' array by appending a new email
      await patientRef.set({
        'caregiver':
            FieldValue.arrayUnion([email]), // Efficient way to add new emails
      }, SetOptions(merge: true)); // Ensures existing data is not overwritten

      print("✅ caregiver email added successfully!");
    } catch (e) {
      throw Exception("Error adding caregiver: $e");
    }
  }
}
