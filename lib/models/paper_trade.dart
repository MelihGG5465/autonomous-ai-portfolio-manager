class PaperTrade {
  final int id;
  final int timestamp;

  final String pair;
  final String side;

  final double quantity;

  final double marketPrice;
  final double executionPrice;

  final double notional;
  final double fee;

  final double realizedPnl;

  const PaperTrade({
    required this.id,
    required this.timestamp,
    required this.pair,
    required this.side,
    required this.quantity,
    required this.marketPrice,
    required this.executionPrice,
    required this.notional,
    required this.fee,
    required this.realizedPnl,
  });

  factory PaperTrade.fromJson(
    Map<String, dynamic> json,
  ) {
    return PaperTrade(
      id: json['id'] as int,

      timestamp:
          json['timestamp'] as int,

      pair:
          json['pair'] as String,

      side:
          json['side'] as String,

      quantity:
          (json['quantity'] as num)
              .toDouble(),

      marketPrice:
          (json['market_price'] as num)
              .toDouble(),

      executionPrice:
          (json['execution_price'] as num)
              .toDouble(),

      notional:
          (json['notional'] as num)
              .toDouble(),

      fee:
          (json['fee'] as num)
              .toDouble(),

      realizedPnl:
          (json['realized_pnl'] as num)
              .toDouble(),
    );
  }
}