import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'api_service.dart';

class TestPage extends StatefulWidget {
  final String userEmail;

  const TestPage({Key? key, required this.userEmail}) : super(key: key);

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  List<Map<String, dynamic>> questions = [];
  List<String?> selectedAnswers = [];
  bool isLoading = true;
  String errorMessage = "";
  bool isSubmitted = false;
  double analysisScore = 0.0;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    fetchQuestions();
  }

  Future<void> fetchQuestions() async {
    setState(() {
      isLoading = true;
      errorMessage = "";
    });

    try {
      final fetchedQuestions = await ApiService.generateMCQs(widget.userEmail);

      setState(() {
        if (fetchedQuestions.isEmpty || fetchedQuestions.length < 3) {
          errorMessage =
              "Not enough memory data available. Using cognitive exercises instead.";
          questions = _getFallbackCognitiveQuestions();
        } else {
          questions = List<Map<String, dynamic>>.from(fetchedQuestions);
        }
        selectedAnswers = List.filled(questions.length, null);
      });
    } catch (e) {
      setState(() {
        errorMessage = "Failed to load questions: ${e.toString()}";
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  List<Map<String, dynamic>> _getFallbackCognitiveQuestions() {
    const fallbackQuestions = [
      {
        "question": "What did you have for breakfast today?",
        "options": ["Cereal", "Toast", "Eggs", "I don't remember"],
        "answer": "I don't remember",
      },
      {
        "question": "Can you name three things you see around you?",
        "options": ["Chair", "Table", "Lamp", "I can't recall"],
        "answer": "Chair",
      },
      {
        "question": "What day of the week is it today?",
        "options": ["Monday", "Tuesday", "Wednesday", "I'm not sure"],
        "answer": "I'm not sure",
      },
    ];
    return fallbackQuestions;
  }

  Future<void> submitAnswers() async {
    if (selectedAnswers.contains(null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select an answer for all questions."),
        ),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      for (int i = 0; i < questions.length; i++) {
        await ApiService.submitMCQAnswer(
          widget.userEmail,
          questions[i]['question'],
          selectedAnswers[i]!,
          questions[i]['answer'],
        );
      }

      final result = await ApiService.getMCQResult(widget.userEmail);

      setState(() {
        analysisScore = (result['score'] ?? 0.0) * 100;
        isSubmitted = true;
      });

      // Save the score to Firestore after calculation
      await saveResultToFirestore();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error submitting answers: ${e.toString()}")),
      );
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  Future<void> saveResultToFirestore() async {
    try {
      DocumentReference resultRef = await FirebaseFirestore.instance
          .collection('user_analysis_scores')
          .add({
        'userEmail': widget.userEmail,
        'score': analysisScore,
        'date': DateTime.now().toIso8601String(),
        'timestamp': FieldValue.serverTimestamp(),
      });

      // ✅ Verify if the result saved successfully
      DocumentSnapshot resultSnapshot = await resultRef.get();

      if (resultSnapshot.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Result saved successfully!')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('⚠️ Result might not have saved properly.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save result: $e')),
      );
    }
  }

  Widget _buildQuestionScreen() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Answer the following questions:",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: questions.length,
              itemBuilder: (context, index) {
                final question = questions[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${index + 1}. ${question['question']}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    ...List<Widget>.from(
                      (question['options'] as List).map(
                        (option) => RadioListTile<String>(
                          title: Text(option),
                          value: option,
                          groupValue: selectedAnswers[index],
                          onChanged: (value) {
                            setState(() => selectedAnswers[index] = value);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                );
              },
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : submitAnswers,
              child: isSubmitting
                  ? const CircularProgressIndicator()
                  : const Text("Submit Answers"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Your Analysis Score:",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            "${analysisScore.toStringAsFixed(2)}%",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: analysisScore >= 70 ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              setState(() {
                isSubmitted = false;
                fetchQuestions();
              });
            },
            child: const Text("Take Another Test"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Memory Test"), // Updated title
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage.isNotEmpty && questions.isEmpty
              ? Center(child: Text(errorMessage))
              : isSubmitted
                  ? _buildResultScreen()
                  : _buildQuestionScreen(),
    );
  }
}
