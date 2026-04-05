


import 'dart:convert';
import 'package:http/http.dart' as http;

class AiService {
  final String baseUrl = "http://10.0.2.2:5000/api/ai"; // .NET backend

  Future<String> askAI(String prompt) async {
    final response = await http.post(
      Uri.parse("$baseUrl/chat"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"message": prompt}),
    );

    final data = jsonDecode(response.body);
    return data["reply"] ?? "No response";
  }
}