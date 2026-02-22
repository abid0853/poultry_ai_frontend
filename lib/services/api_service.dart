import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  // NOTE: If using Android Emulator, use '10.0.2.2' instead of 'localhost'
  // If using a real phone, use your PC's Wi-Fi IP address (e.g., 192.168.1.x)
  static const String baseUrl = "https://iedc-backend-1.onrender.com"; 

  Future<Map<String, dynamic>?> uploadAudio(String filePath) async {
    try {
      var uri = Uri.parse("$baseUrl/predict-audio");
      var request = http.MultipartRequest('POST', uri);
      
      // Attach the file
      request.files.add(await http.MultipartFile.fromPath('audio', filePath));

      print("📤 Sending audio to server...");
      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var json = jsonDecode(responseData);
        print("📥 Server Response: $json");
        return json;
      } else {
        print("❌ Server Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("❌ Connection Error: $e");
      return null;
    }
  }
}