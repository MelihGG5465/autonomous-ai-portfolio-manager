class PortfolioAsset {
  final String symbol;
  final String name;
  final double amount;
  final double price;
  final double value;
  final double allocation;
  final double dailyChange;

  const PortfolioAsset({
    required this.symbol,
    required this.name,
    required this.amount,
    required this.price,
    required this.value,
    required this.allocation,
    required this.dailyChange,
  });
}