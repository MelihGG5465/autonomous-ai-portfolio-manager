class MarketAsset {
  final String symbol;
  final String pair;
  final String name;

  final double price;
  final double change24h;

  final double high24h;
  final double low24h;

  final double volume24h;
  final double quoteVolume24h;

  const MarketAsset({
    required this.symbol,
    required this.pair,
    required this.name,
    required this.price,
    required this.change24h,
    required this.high24h,
    required this.low24h,
    required this.volume24h,
    required this.quoteVolume24h,
  });

  factory MarketAsset.fromJson(Map<String, dynamic> json) {
    return MarketAsset(
      symbol: json['symbol'],
      pair: json['pair'],
      name: json['name'],
      price: (json['price'] as num).toDouble(),
      change24h: (json['change_24h'] as num).toDouble(),
      high24h: (json['high_24h'] as num).toDouble(),
      low24h: (json['low_24h'] as num).toDouble(),
      volume24h: (json['volume_24h'] as num).toDouble(),
      quoteVolume24h: (json['quote_volume_24h'] as num).toDouble(),
    );
  }
}