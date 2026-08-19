class PaperPosition {
  final String pair;

  final double quantity;
  final double averageEntryPrice;
  final double currentPrice;
  final double marketValue;

  final double unrealizedPnl;
  final double unrealizedPnlPercent;

  const PaperPosition({
    required this.pair,
    required this.quantity,
    required this.averageEntryPrice,
    required this.currentPrice,
    required this.marketValue,
    required this.unrealizedPnl,
    required this.unrealizedPnlPercent,
  });

  factory PaperPosition.fromJson(
    Map<String, dynamic> json,
  ) {
    return PaperPosition(
      pair: json['pair'] as String,

      quantity: (json['quantity'] as num).toDouble(),

      averageEntryPrice:
          (json['average_entry_price'] as num).toDouble(),

      currentPrice:
          (json['current_price'] as num).toDouble(),

      marketValue:
          (json['market_value'] as num).toDouble(),

      unrealizedPnl:
          (json['unrealized_pnl'] as num).toDouble(),

      unrealizedPnlPercent:
          (json['unrealized_pnl_percent'] as num).toDouble(),
    );
  }
}


class PaperAccount {
  final double startingCash;
  final double cash;

  final double positionsValue;
  final double equity;

  final double realizedPnl;
  final double unrealizedPnl;

  final double totalPnl;
  final double totalPnlPercent;

  final double totalFees;

  final List<PaperPosition> positions;

  const PaperAccount({
    required this.startingCash,
    required this.cash,
    required this.positionsValue,
    required this.equity,
    required this.realizedPnl,
    required this.unrealizedPnl,
    required this.totalPnl,
    required this.totalPnlPercent,
    required this.totalFees,
    required this.positions,
  });

  factory PaperAccount.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawPositions =
        json['positions'] as List<dynamic>;

    return PaperAccount(
      startingCash:
          (json['starting_cash'] as num).toDouble(),

      cash:
          (json['cash'] as num).toDouble(),

      positionsValue:
          (json['positions_value'] as num).toDouble(),

      equity:
          (json['equity'] as num).toDouble(),

      realizedPnl:
          (json['realized_pnl'] as num).toDouble(),

      unrealizedPnl:
          (json['unrealized_pnl'] as num).toDouble(),

      totalPnl:
          (json['total_pnl'] as num).toDouble(),

      totalPnlPercent:
          (json['total_pnl_percent'] as num).toDouble(),

      totalFees:
          (json['total_fees'] as num).toDouble(),

      positions: rawPositions
          .map(
            (item) => PaperPosition.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}