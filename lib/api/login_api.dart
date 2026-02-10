import 'dart:convert';
import 'package:http/http.dart' as http;

class API {
  static const String _baseUrl = 'https://aptpca.in/api/login.php';
  

  static Future<Map<String, dynamic>> login(String phone, String password) async {
    try {
      final String url = '$_baseUrl?mobile_no=$phone&password=$password';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {'status': 'error', 'message': 'Failed to connect to server'};
      }
    } catch (e) {
      return {'status': 'error', 'message': e.toString()};
    }
  }
}