import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddPatientService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Adds a patient's email in the doctor's 'add_patient' subcollection
  Future<void> addPatientEmail(String email) async {
    final User? doctor = _auth.currentUser;

    if (doctor == null) {
      throw Exception("Doctor not logged in.");
    }

    try {
      // Reference to doctor's document
      final doctorRef = _firestore.collection('doctors').doc(doctor.uid);

      // Update the 'patients' array by appending a new email
      await doctorRef.set({
        'patients':
            FieldValue.arrayUnion([email]), // Efficient way to add new emails
      }, SetOptions(merge: true)); // Ensures existing data is not overwritten

      print("✅ Patient email added successfully!");
    } catch (e) {
      throw Exception("Error adding patient: $e");
    }
  }
}
