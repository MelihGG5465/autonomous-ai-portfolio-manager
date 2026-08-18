import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/market_candle.dart';

class MarketHistoryApiService {
  static const String baseUrl =
      'http://127.0.0.1:8000/api/v1';

  Future<List<MarketCandle>> getCandles({
    required String pair,
    required String interval,
    required int limit,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/markets/$pair/candles',
    ).replace(
      queryParameters: {
        'interval': interval,
        'limit': limit.toString(),
      },
    );

    final response = await http
        .get(uri)
        .timeout(
          const Duration(seconds: 15),
        );

    if (response.statusCode != 200) {
      throw Exception(
        'Market history API error: '
        '${response.statusCode}',
      );
    }

    final List<dynamic> data =
        jsonDecode(response.body);

    return data
        .map(
          (item) => MarketCandle.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}