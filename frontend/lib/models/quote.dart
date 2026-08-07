class Quote {
  const Quote({
    this.symbol,
    this.shortName,
    this.currency = 'USD',
    this.currentPrice,
    this.previousClose,
    this.change,
    this.changePercent,
    this.marketState,
  });

  final String? symbol;
  final String? shortName;
  final String currency;
  final double? currentPrice;
  final double? previousClose;
  final double? change;
  final double? changePercent;
  final String? marketState;

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      symbol: json['symbol'] as String? ?? json['ticker'] as String?,
      shortName: json['shortName'] as String?,
      currency: json['currency'] as String? ?? 'USD',
      currentPrice: _toDouble(json['currentPrice']),
      previousClose: _toDouble(json['previousClose']),
      change: _toDouble(json['change']),
      changePercent: _toDouble(json['changePercent']),
      marketState: json['marketState'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'shortName': shortName,
        'currency': currency,
        'currentPrice': currentPrice,
        'previousClose': previousClose,
        'change': change,
        'changePercent': changePercent,
        'marketState': marketState,
      };

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
