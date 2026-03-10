import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String apiKey = "";
  static const String _apiUrl =
      '=$apiKey';

  static Future<String> sendMessage(String message) async {
    try {
      // Prepend a instruction to keep responses short
      final systemInstruction = "You are a helpful healthcare assistant. Keep your response concise, limited to 4 to 6 lines maximum.";
      
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': "$systemInstruction\n\nUser Question: $message"}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'];
      } else {
        print('API Error: ${response.statusCode} ${response.body}');
        return "Error: ${response.body}";
      }
    } catch (e) {
      print('HTTP Request Error: $e');
      return "Error: An unexpected error occurred.";
    }
  }
}
