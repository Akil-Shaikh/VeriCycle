import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Update with your IP address
  static const String baseUrl = "http://127.0.0.1:5000/api"; 

  static Future<Map<String, dynamic>> login(String email, String password) async {
    return _postRequest('$baseUrl/login', {"email": email, "password": password});
  }

  // MODIFIED: Removed 'dob' for better privacy
  static Future<Map<String, dynamic>> register({
    required String email, 
    required String password, 
    required String role, 
    required String fullName, 
    String? location
  }) async {
    return _postRequest('$baseUrl/register', {
      "email": email, 
      "password": password, 
      "role": role, 
      "full_name": fullName, 
      "location": location
    });
  }

  static Future<List<dynamic>> getMyProducts(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/my_products?user_id=$userId'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['products'] ?? [];
      }
      return [];
    } catch (e) { return []; }
  }

  static Future<Map<String, dynamic>> mintWarranty(String serial, String ownerId, String model, String retailerId) async {
    return _postRequest('$baseUrl/mint', {"serial": serial, "owner_id": ownerId, "model_name": model, "retailer_id": retailerId, "validity": 365});
  }

  static Future<Map<String, dynamic>> transferOwnership(String serial, String newOwnerId) async {
    return _postRequest('$baseUrl/transfer', {"serial": serial, "new_owner_id": newOwnerId});
  }

  static Future<Map<String, dynamic>> addLog(String serial, String details, String centerId) async {
    return _postRequest('$baseUrl/add_log', {"serial": serial, "details": details, "center_id": centerId});
  }

  static Future<Map<String, dynamic>> getHistory(String serial) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/history/$serial'));
      return jsonDecode(response.body);
    } catch (e) { return {"status": "Error", "message": "Connection Error: $e"}; }
  }

  static Future<Map<String, dynamic>> _postRequest(String url, Map<String, dynamic> body) async {
    try {
      final response = await http.post(Uri.parse(url), headers: {"Content-Type": "application/json"}, body: jsonEncode(body));
      return jsonDecode(response.body);
    } catch (e) { return {"status": "Error", "message": "Connection Error: $e"}; }
  }
}