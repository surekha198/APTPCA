import 'dart:convert';
import 'package:http/http.dart' as http;

class CertificateService {
  // Fetch member's name based on user_id and phone
  Future<Map<String, dynamic>> fetchMemberName(String userId, String phone) async {
    final String apiUrl = 'https://aptpca.in/api/user_profile_by_id.php?user_id=$userId&phone=$phone';

    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        // Successfully fetched data
        final data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load profile');
      }
    } catch (e) {
      print('Error during API call: $e');  // Print error if API call fails
      throw Exception('Failed to fetch data');
    }
  }
}
