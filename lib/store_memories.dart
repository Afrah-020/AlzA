import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StoreMemories extends StatefulWidget {
  final String userEmail;

  const StoreMemories({Key? key, required this.userEmail}) : super(key: key);

  @override
  _StoreMemoriesState createState() => _StoreMemoriesState();
}

class _StoreMemoriesState extends State<StoreMemories> {
  List<Map<String, dynamic>> _memories = [];

  @override
  void initState() {
    super.initState();
    fetchAllData();
  }

  Future<void> fetchAllData() async {
    final String apiUrl =
        'http://192.168.140.209:8000/get_all_data?user_email=${widget.userEmail}';

    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _memories = List<Map<String, dynamic>>.from(data['stored_data']);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to fetch data')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stored Memories'),
        backgroundColor: Colors.teal,
      ),
      body: _memories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _memories.length,
              itemBuilder: (context, index) {
                final memory = _memories[index];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    title: Text(
                      memory['memory'],
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    subtitle:
                        memory['type'] == 'image' && memory['image_url'] != null
                            ? Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: GestureDetector(
                                  onTap: () {
                                    // Navigate to the full-screen image view
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => FullScreenImage(
                                          imageUrl: memory['image_url'],
                                        ),
                                      ),
                                    );
                                  },
                                  child: Image.network(
                                    memory['image_url'],
                                    height: 150,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Text('Failed to load image');
                                    },
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                  ),
                );
              },
            ),
    );
  }
}

// Full-screen image view
class FullScreenImage extends StatelessWidget {
  final String imageUrl;

  const FullScreenImage({Key? key, required this.imageUrl}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Full Screen Image'),
        backgroundColor: Colors.teal,
      ),
      body: Center(
        child: InteractiveViewer(
          panEnabled: true, // Allow panning
          boundaryMargin: const EdgeInsets.all(20),
          minScale: 0.5, // Minimum zoom level
          maxScale: 4, // Maximum zoom level
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const Text('Failed to load image');
            },
          ),
        ),
      ),
    );
  }
}
