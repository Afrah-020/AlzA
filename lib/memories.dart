import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'api_service.dart';
import 'recall_memory.dart';
import 'store_memories.dart';

class MemoriesPage extends StatefulWidget {
  final String userEmail;

  const MemoriesPage({super.key, required this.userEmail});

  @override
  _MemoriesPageState createState() => _MemoriesPageState();
}

class _MemoriesPageState extends State<MemoriesPage> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  Uint8List? _webImageBytes;
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isUploadingText = false;
  bool _isUploadingImage = false;
  String _statusMessage = "";
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _textController.addListener(() {
      setState(() {}); // Force rebuild when text input changes
    });
  }

  Future<void> _storeTextMemory() async {
    if (_textController.text.trim().isEmpty) return;

    setState(() {
      _isUploadingText = true;
      _statusMessage = "";
    });

    try {
      debugPrint(
          "Storing text: ${_textController.text.trim()} for user: ${widget.userEmail}");

      var response = await ApiService.storeText(
        _textController.text.trim(),
        widget.userEmail,
      );

      debugPrint("Response from server: $response");

      setState(() {
        _statusMessage = response["message"] ?? "Memory stored successfully!";
        _isError = false;
        _textController.clear();
      });
    } catch (e) {
      debugPrint("Error storing text: $e");

      setState(() {
        _statusMessage = "Error storing text";
        _isError = true;
      });
    } finally {
      setState(() => _isUploadingText = false);
    }
  }

  Future<void> _pickImage() async {
    if (_isUploadingImage) return;

    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      if (kIsWeb) {
        final Uint8List bytes = await image.readAsBytes();
        setState(() => _webImageBytes = bytes);
      } else {
        setState(() => _selectedImage = File(image.path));
      }
    }
  }

  Future<void> _storeImageMemory() async {
    if (_selectedImage == null && _webImageBytes == null) return;

    setState(() {
      _isUploadingImage = true;
      _statusMessage = "";
    });

    try {
      XFile? selectedFile;
      if (kIsWeb && _webImageBytes != null) {
        selectedFile = XFile.fromData(
          _webImageBytes!,
          mimeType: 'image/jpeg',
        );
      } else if (_selectedImage != null) {
        selectedFile = XFile(_selectedImage!.path);
      }

      if (selectedFile != null) {
        var response = await ApiService.storeImage(
          selectedFile,
          _descriptionController.text.trim(),
          widget.userEmail,
        );
        setState(() {
          _statusMessage = response["message"] ?? "Image stored successfully!";
          _isError = false;
          _selectedImage = null;
          _webImageBytes = null;
          _descriptionController.clear();
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = "Error storing image";
        _isError = true;
      });
    } finally {
      setState(() => _isUploadingImage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Memories"),
        centerTitle: true,
        backgroundColor: Colors.blue,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // User Email Display with Icon in the same line
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      widget.userEmail[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10), // Spacing between icon and email
                // User Email Text
                SizedBox(
                  width: MediaQuery.of(context).size.width *
                      0.6, // 60% of screen width
                  child: Text(
                    widget.userEmail,
                    style: const TextStyle(
                      fontSize: 14, // Smaller font size
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    overflow:
                        TextOverflow.ellipsis, // Add ellipsis if text overflows
                    maxLines: 1, // Ensure text stays in one line
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Text Memory Input
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _textController,
                      decoration: const InputDecoration(
                        labelText: "Enter Memory Text",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.text_fields),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _isUploadingText ||
                              _textController.text.trim().isEmpty
                          ? null
                          : _storeTextMemory,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isUploadingText ||
                                _textController.text.trim().isEmpty
                            ? Colors.grey
                            : Colors.blue,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isUploadingText
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text("Store Text Memory"),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Image Memory Upload
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ElevatedButton(
                      onPressed: _isUploadingImage ? null : _pickImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text("Pick Image"),
                    ),
                    if (_selectedImage != null || _webImageBytes != null)
                      Column(
                        children: [
                          const SizedBox(height: 10),
                          kIsWeb
                              ? Image.memory(_webImageBytes!, height: 150)
                              : Image.file(_selectedImage!, height: 150),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _descriptionController,
                            decoration: const InputDecoration(
                              labelText: "Enter Image Description",
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.description),
                            ),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: _isUploadingImage ||
                                    (_selectedImage == null &&
                                        _webImageBytes == null)
                                ? null
                                : _storeImageMemory,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: _isUploadingImage
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Text("Store Image Memory"),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Recall Memories and Stored Memories Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.history,
                    label: "Recall Memories",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              RecallMemoryPage(userEmail: widget.userEmail),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.storage,
                    label: "Stored Memories",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              StoreMemories(userEmail: widget.userEmail),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Status Message Display
            if (_statusMessage.isNotEmpty)
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                color: _isError ? Colors.red[50] : Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    _statusMessage,
                    style: TextStyle(
                      color: _isError ? Colors.red : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: LinearGradient(
              colors: [Colors.blue.shade400, Colors.blue.shade700],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: Colors.white),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
