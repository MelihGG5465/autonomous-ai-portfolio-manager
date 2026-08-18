class MarketCandle {
  final int openTime;
  final int closeTime;

  final double open;
  final double high;
  final double low;
  final double close;

  final double volume;
  final double quoteVolume;

  final int trades;

  const MarketCandle({
    required this.openTime,
    required this.closeTime,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.volume,
    required this.quoteVolume,
    required this.trades,
  });

  factory MarketCandle.fromJson(
    Map<String, dynamic> json,
  ) {
    return MarketCandle(
      openTime: json['open_time'] as int,
      closeTime: json['close_time'] as int,
      open: (json['open'] as num).toDouble(),
      high: (json['high'] as num).toDouble(),
      low: (json['low'] as num).toDouble(),
      close: (json['close'] as num).toDouble(),
      volume: (json['volume'] as num).toDouble(),
      quoteVolume:
          (json['quote_volume'] as num).toDouble(),
      trades: json['trades'] as int,
    );
  }
}