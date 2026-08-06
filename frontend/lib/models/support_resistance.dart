class StrikeLevel {
  const StrikeLevel({
    required this.strike,
    this.openInterest = 0,
    this.volume = 0,
    this.lastPrice = 0,
  });

  final double strike;
  final double openInterest;
  final double volume;
  final double lastPrice;

  factory StrikeLevel.fromJson(Map<String, dynamic> json) {
    return StrikeLevel(
      strike: (json['strike'] as num?)?.toDouble() ?? 0,
      openInterest: (json['openInterest'] as num?)?.toDouble() ?? 0,
      volume: (json['volume'] as num?)?.toDouble() ?? 0,
      lastPrice: (json['lastPrice'] as num?)?.toDouble() ?? 0,
    );
  }
}

class SupportResistance {
  const SupportResistance({
    required this.ticker,
    required this.support,
    required this.resistance,
    this.selectedExpiry,
    this.currentPrice,
  });

  final String ticker;
  final StrikeLevel support;
  final StrikeLevel resistance;
  final String? selectedExpiry;
  final double? currentPrice;

  factory SupportResistance.fromJson(Map<String, dynamic> json) {
    return SupportResistance(
      ticker: (json['ticker'] as String? ?? '').toUpperCase(),
      support: StrikeLevel.fromJson(
        json['support'] as Map<String, dynamic>? ?? const {},
      ),
      resistance: StrikeLevel.fromJson(
        json['resistance'] as Map<String, dynamic>? ?? const {},
      ),
      selectedExpiry: json['selectedExpiry'] as String?,
      currentPrice: (json['currentPrice'] as num?)?.toDouble(),
    );
  }
}
