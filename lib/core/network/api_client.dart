import 'dart:convert';
import 'package:http/http.dart' as http;
import '../error/failures.dart';

class ApiClient {
  final http.Client client;

  ApiClient({http.Client? client}) : client = client ?? http.Client();

  Future<dynamic> get(String url) async {
    try {
      final response = await client.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final decodedJson = json.decode(response.body);
        if (decodedJson['code'] == 200) {
          return decodedJson['data'];
        } else {
          throw ServerFailure(decodedJson['status'] ?? 'API error');
        }
      } else {
        throw ServerFailure('Server returned status code ${response.statusCode}');
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw NetworkFailure(e.toString());
    }
  }
}
