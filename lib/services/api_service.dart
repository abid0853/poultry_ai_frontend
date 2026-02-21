import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  // Replace with your actual Render URL
  static const String baseUrl = "http://127.0.0.1:5000";

  // 1. AUDIO PREDICTION
  Future<Map<String, dynamic>?> uploadAudio(String filePath) async {
    try {
      var uri = Uri.parse("$baseUrl/predict");
      var request = http.MultipartRequest('POST', uri);
      request.files.add(await http.MultipartFile.fromPath('audio', filePath));

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        return jsonDecode(responseData);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  // 2. VISUAL PREDICTION (NEW)
  Future<Map<String, dynamic>> predictImage(File imageFile) async {
    try {
      var uri = Uri.parse("$baseUrl/predict_visual");
      var request = http.MultipartRequest('POST', uri);

      // key must be 'image' to match flask
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );

      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        return jsonDecode(responseData);
      } else {
        return {"status": "Server Error", "confidence": "0%"};
      }
    } catch (e) {
      return {"status": "Connection Error", "confidence": "0%"};
    }
  }
}
