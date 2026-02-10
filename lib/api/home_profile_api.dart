import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://aptpca.in/api/';
  
  static get user_Id => null;

  static Future<Map<String, dynamic>> fetchUserProfileData(String user_Id) async {
    final response = await http.get(Uri.parse('${baseUrl}user_profile_by_id.php?user_id=$user_Id'));
    

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load profile');
    }
  }
}
