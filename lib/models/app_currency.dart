enum AppCurrency {
  usd(
    code: 'USD',
    symbol: '\$',
    name: 'US Dollar',
  ),
  eur(
    code: 'EUR',
    symbol: '€',
    name: 'Euro',
  ),
  tryCurrency(
    code: 'TRY',
    symbol: '₺',
    name: 'Turkish Lira',
  );

  final String code;
  final String symbol;
  final String name;

  const AppCurrency({
    required this.code,
    required this.symbol,
    required this.name,
  });
}