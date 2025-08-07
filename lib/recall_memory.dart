import 'package:flutter/material.dart';
import 'api_service.dart';

class RecallMemoryPage extends StatefulWidget {
  final String userEmail;

  const RecallMemoryPage({super.key, required this.userEmail});

  @override
  State<RecallMemoryPage> createState() => _RecallMemoryPageState();
}

class _RecallMemoryPageState extends State<RecallMemoryPage> {
  final TextEditingController _queryController = TextEditingController();
  List<dynamic> _memories = [];
  String _aiResponse = ''; // ✅ Stores AI response
  bool _isLoading = false;
  String _errorMessage = '';

  void _recallMemory() async {
    if (_queryController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = "Please enter a search query.";
        _memories = [];
        _aiResponse = ''; // Reset AI response
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _aiResponse = '';
    });

    try {
      final response = await ApiService.recallMemory(
        _queryController.text.trim(),
        widget.userEmail,
      );

      setState(() {
        _memories = response['relevant_memories'] ?? [];
        _aiResponse = response['ai_response'] ?? 'No AI response available.';

        if (_memories.isEmpty) {
          _errorMessage = "No relevant memories found.";
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = "Error retrieving memory: $e";
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recall Memory')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _queryController,
              decoration: const InputDecoration(
                labelText: 'Search Memory',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _recallMemory,
              child: const Text('Recall Memory'),
            ),
            const SizedBox(height: 10),

            if (_isLoading) const CircularProgressIndicator(),

            if (_errorMessage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),

            // ✅ Display AI-generated response
            if (_aiResponse.isNotEmpty)
              Card(
                color: Colors.blue[50],
                margin: const EdgeInsets.symmetric(vertical: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "AI Response:",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(_aiResponse),
                    ],
                  ),
                ),
              ),

            Expanded(
              child: _memories.isEmpty
                  ? (!_isLoading && _errorMessage.isEmpty
                      ? const Center(child: Text("No memories to display."))
                      : const SizedBox())
                  : ListView.builder(
                      itemCount: _memories.length,
                      itemBuilder: (context, index) {
                        var memory = _memories[index];
                        bool hasImage = memory.containsKey('image_url') &&
                            (memory['image_url']?.isNotEmpty ?? false);
                        double similarityScore =
                            (memory['similarity_score'] ?? 0.0) * 100;

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (hasImage)
                                  Center(
                                    child: SizedBox(
                                      width: 200,
                                      height: 200,
                                      child: Image.network(
                                        memory['image_url'].startsWith('http')
                                            ? memory['image_url']
                                            : '${ApiService.baseUrl}${memory['image_url']}',
                                        fit: BoxFit.cover,
                                        headers: const {
                                          'Access-Control-Allow-Origin': '*',
                                        },
                                        loadingBuilder: (
                                          context,
                                          child,
                                          progress,
                                        ) {
                                          if (progress == null) return child;
                                          return const Center(
                                            child: CircularProgressIndicator(),
                                          );
                                        },
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const Icon(
                                          Icons.broken_image,
                                          size: 100,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                Text(
                                  memory['memory'] ?? 'No Description',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Similarity: ${similarityScore.toStringAsFixed(2)}%',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
