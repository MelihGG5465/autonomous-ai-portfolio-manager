import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/technical_analysis.dart';

class TechnicalAnalysisApiService {
  static const String baseUrl =
      'http://127.0.0.1:8000/api/v1';

  Future<TechnicalAnalysis> getTechnicalAnalysis({
    required String pair,
    required String interval,
    int limit = 200,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/markets/$pair/technical-analysis',
    ).replace(
      queryParameters: {
        'interval': interval,
        'limit': limit.toString(),
      },
    );

    final response = await http
        .get(
          uri,
        )
        .timeout(
          const Duration(
            seconds: 15,
          ),
        );

    if (response.statusCode != 200) {
      throw Exception(
        'Technical analysis API error: '
        '${response.statusCode}',
      );
    }

    final Map<String, dynamic> data =
        jsonDecode(
          response.body,
        ) as Map<String, dynamic>;

    return TechnicalAnalysis.fromJson(
      data,
    );
  }
}