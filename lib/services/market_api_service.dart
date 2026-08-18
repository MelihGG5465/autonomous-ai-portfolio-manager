import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/market_asset.dart';


class MarketApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api/v1';

  Future<List<MarketAsset>> getMarkets() async {
    final response = await http
        .get(
          Uri.parse('$baseUrl/markets'),
        )
        .timeout(
          const Duration(seconds: 10),
        );

    if (response.statusCode != 200) {
      throw Exception(
        'Market API error: ${response.statusCode}',
      );
    }

    final List<dynamic> jsonData = jsonDecode(response.body);

    return jsonData
        .map(
          (item) => MarketAsset.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}