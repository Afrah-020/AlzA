import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PatientProgressPage extends StatefulWidget {
  final String userEmail;

  const PatientProgressPage({Key? key, required this.userEmail})
      : super(key: key);

  @override
  State<PatientProgressPage> createState() => _PatientProgressPageState();
}

class _PatientProgressPageState extends State<PatientProgressPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<String> patientEmails = [];
  bool isLoading = true;
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    fetchPatients();
  }

  Future<void> fetchPatients() async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    try {
      final doctor = _auth.currentUser;
      if (doctor == null) throw Exception("Doctor not logged in.");

      final doctorSnapshot =
          await _firestore.collection('doctors').doc(doctor.uid).get();

      if (doctorSnapshot.exists) {
        final data = doctorSnapshot.data();
        setState(
            () => patientEmails = List<String>.from(data?['patients'] ?? []));
      } else {
        setState(() => errorMessage = "Doctor document not found.");
      }
    } catch (e) {
      setState(
          () => errorMessage = "Failed to fetch patients: ${e.toString()}");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Patient Progress",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(
                  child: Text(
                    errorMessage,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.red,
                    ),
                  ),
                )
              : patientEmails.isEmpty
                  ? const Center(
                      child: Text(
                        "No patients found.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: patientEmails.length,
                      itemBuilder: (context, index) => Card(
                        margin: const EdgeInsets.symmetric(
                            vertical: 8.0, horizontal: 16.0),
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16.0),
                          title: Text(
                            patientEmails[index],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PatientAnalysisPage(
                                  patientEmail: patientEmails[index]),
                            ),
                          ),
                        ),
                      ),
                    ),
    );
  }
}

class PatientAnalysisPage extends StatefulWidget {
  final String patientEmail;

  const PatientAnalysisPage({Key? key, required this.patientEmail})
      : super(key: key);

  @override
  State<PatientAnalysisPage> createState() => _PatientAnalysisPageState();
}

class _PatientAnalysisPageState extends State<PatientAnalysisPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> analysisScores = [];
  bool isLoading = true;
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    fetchAnalysisScores();
  }

  Future<void> fetchAnalysisScores() async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    try {
      final querySnapshot = await _firestore
          .collection('user_analysis_scores')
          .where('userEmail', isEqualTo: widget.patientEmail)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        setState(() => analysisScores =
            querySnapshot.docs.map((doc) => doc.data()).toList());
      } else {
        setState(() => errorMessage = "No analysis scores found.");
      }
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        setState(
            () => errorMessage = "Permission denied. Check Firestore rules.");
      } else if (e.message?.contains('index') == true) {
        setState(() => errorMessage =
            "Missing Firestore index. Create one via Firebase Console.");
      } else {
        setState(() => errorMessage = "Firestore error: ${e.message}");
      }
    } catch (e) {
      setState(() =>
          errorMessage = "Failed to fetch analysis scores: ${e.toString()}");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Analysis Scores",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty
              ? Center(
                  child: Text(
                    errorMessage,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.red,
                    ),
                  ),
                )
              : analysisScores.isEmpty
                  ? const Center(
                      child: Text(
                        "No analysis scores found.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: analysisScores.length,
                      itemBuilder: (context, index) {
                        final score = analysisScores[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 16.0),
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Score: ${score['score'] ?? 'N/A'}%",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blueAccent,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "Date: ${score['date'] ?? 'Unknown'}",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
