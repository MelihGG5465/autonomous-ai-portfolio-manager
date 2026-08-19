class TechnicalAnalysis {
  final String pair;
  final String interval;

  final double lastPrice;

  final double rsi;

  final double ema20;
  final double ema50;

  final double macd;
  final double macdSignal;
  final double macdHistogram;

  final double atr;

  final double volatility;
  final double momentum;

  final double technicalScore;

  final String signal;

  const TechnicalAnalysis({
    required this.pair,
    required this.interval,
    required this.lastPrice,
    required this.rsi,
    required this.ema20,
    required this.ema50,
    required this.macd,
    required this.macdSignal,
    required this.macdHistogram,
    required this.atr,
    required this.volatility,
    required this.momentum,
    required this.technicalScore,
    required this.signal,
  });

  factory TechnicalAnalysis.fromJson(
    Map<String, dynamic> json,
  ) {
    return TechnicalAnalysis(
      pair: json['pair'] as String,
      interval: json['interval'] as String,

      lastPrice:
          (json['last_price'] as num).toDouble(),

      rsi:
          (json['rsi'] as num).toDouble(),

      ema20:
          (json['ema_20'] as num).toDouble(),

      ema50:
          (json['ema_50'] as num).toDouble(),

      macd:
          (json['macd'] as num).toDouble(),

      macdSignal:
          (json['macd_signal'] as num).toDouble(),

      macdHistogram:
          (json['macd_histogram'] as num).toDouble(),

      atr:
          (json['atr'] as num).toDouble(),

      volatility:
          (json['volatility'] as num).toDouble(),

      momentum:
          (json['momentum'] as num).toDouble(),

      technicalScore:
          (json['technical_score'] as num).toDouble(),

      signal:
          json['signal'] as String,
    );
  }
}