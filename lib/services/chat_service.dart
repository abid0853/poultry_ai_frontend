import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatService {
  // 🟢 REPLACE WITH YOUR NEW GROQ KEY (starts with gsk_...)
  static const String _apiKey = "YOUR_GROQ_API_KEY";

  // Groq API Endpoint
  static const String _baseUrl =
      "https://api.groq.com/openai/v1/chat/completions";

  Future<String> sendMessage(String message) async {
    try {
      final url = Uri.parse(_baseUrl);

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          // We use the Llama 3 model which is FREE, FAST, and SMART
          "model": "llama-3.3-70b-versatile",
          "messages": [
            {
              // 🧠 UPGRADED BRAIN: No limits, focused on solving problems
              "role": "system",
              "content":
                  "You are Dr. Hen, a highly experienced veterinary expert specializing in poultry farming. "
                  "Your mission is to save flocks and help farmers succeed. "
                  "Provide detailed, comprehensive advice on diagnosing diseases, specific treatments (medication/vaccination), "
                  "feed management, and coop hygiene. "
                  "If a user describes symptoms, give a diagnosis and step-by-step cure. "
                  "Do not limit your response length; explain fully and clearly.",
            },
            {"role": "user", "content": message},
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        return "Error ${response.statusCode}: Try again later.";
      }
    } catch (e) {
      return "Connection error. Check your internet.";
    }
  }
}
