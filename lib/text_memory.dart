import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'api_service.dart';

class TextMemoryPage extends StatefulWidget {
  const TextMemoryPage({super.key});

  @override
  TextMemoryPageState createState() => TextMemoryPageState();
}

class TextMemoryPageState extends State<TextMemoryPage> {
  final TextEditingController _textController = TextEditingController();
  String _statusMessage = "";
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _textController.addListener(() {
      setState(() {}); // Ensure UI updates when text changes
    });
  }

  Future<void> storeText() async {
    if (_textController.text.trim().isEmpty) return;

    String? userEmail = FirebaseAuth.instance.currentUser?.email;
    if (userEmail == null || userEmail.isEmpty) {
      setState(() => _statusMessage = "Error: User email is not available.");
      return;
    }

    setState(() {
      _isUploading = true;
      _statusMessage = "";
    });

    try {
      debugPrint(
          "Storing text: ${_textController.text.trim()} for user: $userEmail");

      var response =
          await ApiService.storeText(_textController.text.trim(), userEmail);

      debugPrint("Response from server: $response");

      setState(() {
        _statusMessage = response["message"] ?? "Memory stored successfully!";
        _textController.clear();
      });
    } catch (e) {
      debugPrint("Error storing text: $e");
      setState(() => _statusMessage = "Error storing text. Please try again.");
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Store Text Memory")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _textController,
              decoration: const InputDecoration(
                labelText: "Enter Memory",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _isUploading || _textController.text.trim().isEmpty
                  ? null
                  : storeText,
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    _isUploading || _textController.text.trim().isEmpty
                        ? Colors.grey
                        : Colors.blue,
              ),
              child: _isUploading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text("Store Text"),
            ),
            const SizedBox(height: 10),
            Text(
              _statusMessage,
              style: TextStyle(
                  color: _statusMessage.contains("Error")
                      ? Colors.red
                      : Colors.blue),
            ),
          ],
        ),
      ),
    );
  }
}
