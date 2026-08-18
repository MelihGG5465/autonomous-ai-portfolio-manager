import 'package:flutter/material.dart';

import '../models/app_currency.dart';
import '../services/fx_api_service.dart';


class CurrencyController extends ChangeNotifier {
  CurrencyController._();

  static final CurrencyController instance =
      CurrencyController._();

  final FxApiService _fxApiService =
      FxApiService();

  AppCurrency _selectedCurrency =
      AppCurrency.usd;

  Map<String, double> _rates = {
    'USD': 1.0,
  };

  bool _loading = false;

  String? _error;


  AppCurrency get selectedCurrency =>
      _selectedCurrency;

  bool get loading => _loading;

  String? get error => _error;


  Future<void> loadRates() async {
    _loading = true;
    _error = null;

    notifyListeners();

    try {
      _rates = await _fxApiService.getRates();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;

      notifyListeners();
    }
  }


  bool setCurrency(
    AppCurrency currency,
  ) {
    if (
        currency != AppCurrency.usd &&
        !_rates.containsKey(currency.code)
    ) {
      return false;
    }

    _selectedCurrency = currency;

    notifyListeners();

    return true;
  }


  double convertFromUsd(
    double usdValue,
  ) {
    final rate =
        _rates[_selectedCurrency.code];

    if (rate == null) {
      return usdValue;
    }

    return usdValue * rate;
  }


  String formatFromUsd(
    double usdValue, {
    int decimals = 2,
  }) {
    final converted =
        convertFromUsd(usdValue);

    return '${_selectedCurrency.symbol}'
        '${_formatNumber(converted, decimals)}';
  }

String formatSignedFromUsd(
  double usdValue, {
  int decimals = 2,
}) {
  final formatted = formatFromUsd(
    usdValue.abs(),
    decimals: decimals,
  );

  if (usdValue > 0) {
    return '+$formatted';
  }

  if (usdValue < 0) {
    return '-$formatted';
  }

  return formatted;
}

  String _formatNumber(
    double value,
    int decimals,
  ) {
    final fixed =
        value.toStringAsFixed(decimals);

    final parts = fixed.split('.');

    final integerPart = parts[0];
    final decimalPart =
        parts.length > 1
            ? parts[1]
            : '';

    final buffer = StringBuffer();

    for (
      int i = 0;
      i < integerPart.length;
      i++
    ) {
      final positionFromRight =
          integerPart.length - i;

      buffer.write(integerPart[i]);

      if (
          positionFromRight > 1 &&
          positionFromRight % 3 == 1
      ) {
        buffer.write(',');
      }
    }

    if (decimals > 0) {
      buffer.write('.');
      buffer.write(decimalPart);
    }

    return buffer.toString();
  }
}