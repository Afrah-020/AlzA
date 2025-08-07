import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class ChatWithAIPage extends StatefulWidget {
  @override
  _ChatWithAIPageState createState() => _ChatWithAIPageState();
}

class _ChatWithAIPageState extends State<ChatWithAIPage> {
  final TextEditingController _messageController = TextEditingController();
  late stt.SpeechToText _speech;
  bool _isListening = false;
  List<Map<String, String>> messages = [];
  bool _isLoading = false;
  final String backendUrl = "http://192.168.140.209:8000/chat";
  final String historyUrl = "http://192.168.140.209:8000/history";
  Map<String, List<Map<String, dynamic>>> sessionChatHistory = {};

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _fetchChatHistory();
  }

  String getFormattedEmail() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return user.email!.replaceAll('@', '').replaceAll('.', '');
    }
    return "unknown_user";
  }

  Future<void> _fetchChatHistory() async {
    String userEmail = getFormattedEmail();
    try {
      final response =
          await http.get(Uri.parse('$historyUrl?user_email=$userEmail'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.containsKey('history')) {
          List history = data['history'];
          Map<String, List<Map<String, dynamic>>> groupedHistory = {};
          for (var message in history) {
            String timestamp = message['timestamp']?.toString() ?? '';
            String formattedDate = timestamp.isNotEmpty
                ? DateFormat('yyyy-MM-dd').format(DateTime.parse(timestamp))
                : '';

            if (!groupedHistory.containsKey(formattedDate)) {
              groupedHistory[formattedDate] = [];
            }
            groupedHistory[formattedDate]!.add({
              "user_message": message['user_message'] ?? '',
              "bot_response": message['bot_response'] ?? '',
              "timestamp": timestamp,
            });
          }
          setState(() {
            sessionChatHistory = groupedHistory;
          });
        }
      }
    } catch (e) {
      print("Exception while fetching chat history: $e");
    }
  }

  void _sendMessage() async {
    String userMessage = _messageController.text.trim();
    if (userMessage.isEmpty) return;

    setState(() {
      messages.add({"message": userMessage, "type": "sent"});
      _messageController.clear();
      _isLoading = true;
    });

    String userEmail = getFormattedEmail();
    String aiResponse = await _getAIResponse(userMessage, userEmail);

    setState(() {
      messages.add({"message": aiResponse, "type": "received"});
      _isLoading = false;
    });
  }

  Future<String> _getAIResponse(String userMessage, String userEmail) async {
    try {
      final response = await http.post(
        Uri.parse(backendUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"user_email": userEmail, "message": userMessage}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['response'] ?? "I couldn't understand that.";
      } else {
        return "Error: ${response.statusCode} - ${response.body}";
      }
    } catch (e) {
      return "Error: Unable to reach the server. Please check your connection.";
    }
  }

  void _startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(onResult: (result) {
        setState(() {
          _messageController.text = result.recognizedWords;
        });
      });
    }
  }

  Widget _buildChatHistoryList() {
    return ListView(
      children: sessionChatHistory.entries.map((entry) {
        return ListTile(
          title: Text("Chat Session: ${entry.key}"),
          onTap: () {
            setState(() {
              messages.clear();
              entry.value.forEach((message) {
                messages.add({
                  "message": message['user_message'].toString(),
                  "type": "sent"
                });
                messages.add({
                  "message": message['bot_response'].toString(),
                  "type": "received"
                });
              });
            });
            Navigator.pop(context);
          },
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userEmail = user?.email ?? 'unknown_user';

    return Scaffold(
      appBar: AppBar(
        title: Text("Chat with AlzA AI"),
        actions: [
          CircleAvatar(
            backgroundImage: NetworkImage(
                "https://cdn.builder.io/api/v1/image/assets/TEMP/dd6434d9446f9df5833dfc1593672e33fbde2598afd1d9386fcbc17dc86c2735"),
          ),
          SizedBox(width: 10),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(''),
              accountEmail: Text(userEmail), // Only showing account email
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.grey,
                child: Icon(Icons.person, color: Colors.white),
              ),
            ),
            ListTile(
              title: Text("New Chat"),
              onTap: () {
                setState(() {
                  messages.clear();
                });
                Navigator.pop(context);
              },
            ),
            Expanded(child: _buildChatHistoryList()),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final messageData = messages[index];
                return Align(
                  alignment: messageData['type'] == 'sent'
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.all(12),
                    margin: EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    decoration: BoxDecoration(
                      color: messageData['type'] == 'sent'
                          ? Colors.blueAccent
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(messageData['message']!),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    onSubmitted: (_) => _sendMessage(),
                    decoration: InputDecoration(
                      hintText: "Enter a message...",
                      suffixIcon: IconButton(
                        icon: Icon(Icons.mic),
                        onPressed: _startListening,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
