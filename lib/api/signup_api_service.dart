import 'package:http/http.dart' as http;
import 'dart:convert';

class SignUpApiService {
  Future<Map<String, dynamic>> signUp(Map<String, String> formData) async {
    print('SignUpApiService: Starting signUp');
    try {
      // Create a multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('https://aptpca.in/api/signup_api.php'),
      );

      // Add form fields to the request
      formData.forEach((key, value) {
        request.fields[key] = value;
        print('SignUpApiService: Field $key: $value');
      });

      // Set headers
      request.headers['Accept'] = 'application/json';
      print('SignUpApiService: Headers: ${request.headers}');

      // Send the request
      final response = await request.send();
      print('SignUpApiService: Request sent to ${request.url}');
      print('SignUpApiService: Response status: ${response.statusCode}');

      // Read response body
      final responseBody = await response.stream.bytesToString();
      print('SignUpApiService: Response body: $responseBody');

      try {
        final responseData = json.decode(responseBody);
        if (response.statusCode == 200) {
          return responseData;
        } else {
          return {
            'status': 'error',
            'message': 'Server error: ${response.statusCode}',
          };
        }
      } catch (e) {
        print('SignUpApiService: Error parsing response JSON: $e');
        return {
          'status': 'error',
          'message': 'Invalid server response: $e',
        };
      }
    } catch (e) {
      print('SignUpApiService: Network error: $e');
      return {
        'status': 'error',
        'message': 'Network error: $e',
      };
    }
  }
}