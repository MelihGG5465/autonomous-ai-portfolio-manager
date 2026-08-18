import 'dart:convert';

import 'package:http/http.dart' as http;


class FxApiService {
  static const String baseUrl =
      'http://127.0.0.1:8000/api/v1';

  Future<Map<String, double>> getRates() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/fx'),
        )
        .timeout(
          const Duration(seconds: 10),
        );

    if (response.statusCode != 200) {
      throw Exception(
        'FX API error: ${response.statusCode}',
      );
    }

    final Map<String, dynamic> jsonData =
        jsonDecode(response.body);

    final Map<String, dynamic> rawRates =
        jsonData['rates'];

    return rawRates.map(
      (key, value) => MapEntry(
        key,
        (value as num).toDouble(),
      ),
    );
  }
}