import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ApiService {
  // 🔹 Base URL setup — emulator, physical devices, and web support
  static const String baseUrl = "http://192.168.140.209:8000";
  // Android Emulator: "http://10.0.2.2:8000"
  // Physical Devices: use local network IP

  // 🔹 Centralized POST request handler with improved error handling
  static Future<Map<String, dynamic>> _postRequest(
    String endpoint,
    dynamic body,
  ) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/$endpoint"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          "❌ [$endpoint] Request failed with status ${response.statusCode}: ${response.body}",
        );
      }
    } catch (e) {
      throw Exception("❌ [$endpoint] Network error: $e");
    }
  }

  // 🔹 Store text memory
  static Future<Map<String, dynamic>> storeText(
    String text,
    String userEmail,
  ) async {
    return _postRequest("store_text", {"text": text, "user_email": userEmail});
  }

  // 🔹 Store image with description (supports web & mobile)
  static Future<Map<String, dynamic>> storeImage(
    XFile image,
    String description,
    String userEmail,
  ) async {
    try {
      var request = http.MultipartRequest(
        "POST",
        Uri.parse("$baseUrl/store_image"),
      )..fields.addAll({"description": description, "user_email": userEmail});

      if (kIsWeb) {
        Uint8List bytes = await image.readAsBytes();
        request.files.add(
          http.MultipartFile.fromBytes("image", bytes, filename: image.name),
        );
      } else {
        request.files.add(
          await http.MultipartFile.fromPath("image", image.path),
        );
      }

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return jsonDecode(responseData);
      } else {
        throw Exception(
          "❌ [storeImage] Failed with status ${response.statusCode}: $responseData",
        );
      }
    } catch (e) {
      throw Exception("❌ [storeImage] Network error: $e");
    }
  }

  // 🔹 Recall memory (retrieves AI-generated response & relevant memories)
  static Future<Map<String, dynamic>> recallMemory(
    String query,
    String userEmail,
  ) async {
    try {
      var data = await _postRequest("recall_memory", {
        "query": query,
        "user_email": userEmail,
      });

      return {
        "relevant_memories": data["relevant_memories"] ?? [],
        "ai_response": data["ai_response"] ?? "No response generated.",
      };
    } catch (e) {
      throw Exception("❌ [recallMemory] Network error: $e");
    }
  }

  // 🔹 Generate up to 3 MCQs (falls back to cognitive health questions)
  static Future<List<Map<String, dynamic>>> generateMCQs(
    String userEmail,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/generate_mcqs'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"user_email": userEmail}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // ✅ Handle flexible response types (List of MCQs or a single fallback)
        if (data is List) {
          return data
              .map((mcq) => mcq as Map<String, dynamic>)
              .where(
                (mcq) =>
                    mcq.containsKey("question") &&
                    mcq.containsKey("options") &&
                    mcq.containsKey("answer"),
              )
              .toList();
        } else if (data is Map<String, dynamic> &&
            data.containsKey("question")) {
          return [data]; // Handle single MCQ fallback
        } else {
          throw Exception("Invalid MCQ response format: ${response.body}");
        }
      } else {
        throw Exception("Failed to fetch MCQs: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("❌ [generateMCQs] Network error: $e");
    }
  }

  // 🔹 Submit user's MCQ answer with correct answer for comparison
  static Future<Map<String, dynamic>> submitMCQAnswer(
    String userEmail,
    String question,
    String selectedOption,
    String correctAnswer,
  ) async {
    return _postRequest("submit_answer", {
      "user_email": userEmail,
      "question": question,
      "selected_option": selectedOption,
      "correct_answer": correctAnswer,
    });
  }

  // 🔹 Fetch final MCQ result after answering all questions (string support added)
  static Future<Map<String, dynamic>> getMCQResult(String userEmail) async {
    try {
      // 🔥 Supports both JSON and plain string requests
      return await _postRequest("get_mcq_result", {"user_email": userEmail});
    } catch (e) {
      throw Exception("❌ [getMCQResult] Network error: $e");
    }
  }
}
