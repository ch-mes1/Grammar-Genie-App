import 'dart:convert';
import 'package:http/http.dart' as http;

class GrammarApiService {
  // IMPORTANT: Replace this with your computer's local IP address.
  // Do NOT use localhost or 127.0.0.1 if you are testing on a real device.
  static const String _baseUrl = 'https://0f5b57a66c9b.ngrok-free.app';

  // A method to call the /correct endpoint
  static Future<String> correctText(String text, String language) async {
    final url = Uri.parse('$_baseUrl/correct');

    try {
      // Make the POST request
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'text': text, 'language': language}),
      );

      // Check if the request was successful
      if (response.statusCode == 200) {
        // Decode the JSON response
        final jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));
        return jsonResponse['corrected_text'] ?? 'Could not get correction.';
      } else {
        // Handle server errors (e.g., 400, 500)
        print('Server error: ${response.statusCode}');
        print('Response body: ${response.body}');
        return 'Error: Could not connect to the server.';
      }
    } catch (e) {
      // Handle network errors (e.g., no internet, server is down)
      print('Network error: $e');
      return 'Error: Connection failed. Please check your internet and server.';
    }
  }
}
