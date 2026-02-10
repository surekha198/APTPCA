import 'dart:convert';
import 'package:http/http.dart' as http;

class ProfileApi {
  // Fetch user profile based on user_id and phone
  Future<Map<String, dynamic>> fetchUserProfile(String userId, String phone) async {
    final String apiUrl = 'https://aptpca.in/api/user_profile_by_id.php?user_id=$userId&phone=$phone';
    final response = await http.get(Uri.parse(apiUrl));

    if (response.statusCode == 200) {
      // Successfully fetched data
      final data = json.decode(response.body);
      return data;
    } else {
      throw Exception('Failed to load profile');
    }
  }
}
