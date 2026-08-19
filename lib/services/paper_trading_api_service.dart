import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/paper_account.dart';
import '../models/paper_trade.dart';


class PaperTradingApiService {
  static const String baseUrl =
      'http://127.0.0.1:8000/api/v1';


  // =====================================================
  // ACCOUNT
  // =====================================================

  Future<PaperAccount> getAccount() async {
    final uri = Uri.parse(
      '$baseUrl/paper/account',
    );

    final response = await http
        .get(uri)
        .timeout(
          const Duration(
            seconds: 15,
          ),
        );

    if (response.statusCode != 200) {
      throw Exception(
        'Paper account API error: '
        '${response.statusCode}',
      );
    }

    final data =
        jsonDecode(
          response.body,
        ) as Map<String, dynamic>;

    return PaperAccount.fromJson(
      data,
    );
  }


  // =====================================================
  // TRADES
  // =====================================================

  Future<List<PaperTrade>>
      getTrades() async {
    final uri = Uri.parse(
      '$baseUrl/paper/trades',
    );

    final response = await http
        .get(uri)
        .timeout(
          const Duration(
            seconds: 15,
          ),
        );

    if (response.statusCode != 200) {
      throw Exception(
        'Paper trades API error: '
        '${response.statusCode}',
      );
    }

    final data =
        jsonDecode(
          response.body,
        ) as List<dynamic>;

    return data
        .map(
          (item) =>
              PaperTrade.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }


  // =====================================================
  // MARKET ORDER
  // =====================================================

  Future<PaperTrade> createMarketOrder({
    required String pair,
    required String side,
    required double amount,
    required String amountType,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/paper/orders/market',
    );

    final response = await http
        .post(
          uri,

          headers: {
            'Content-Type':
                'application/json',
          },

          body: jsonEncode({
            'pair':
                pair,

            'side':
                side,

            'amount':
                amount,

            'amount_type':
                amountType,
          }),
        )
        .timeout(
          const Duration(
            seconds: 15,
          ),
        );

    if (response.statusCode != 200) {
      String message =
          'Paper order failed';

      try {
        final errorData =
            jsonDecode(
              response.body,
            );

        if (
            errorData is Map<String, dynamic> &&
            errorData['detail'] != null
        ) {
          message =
              errorData['detail'].toString();
        }
      } catch (_) {
        message =
            'Paper order API error: '
            '${response.statusCode}';
      }

      throw Exception(
        message,
      );
    }

    final data =
        jsonDecode(
          response.body,
        ) as Map<String, dynamic>;

    return PaperTrade.fromJson(
      data,
    );
  }
}