class OptionContract {
  const OptionContract({
    required this.type,
    this.contractSymbol,
    required this.strike,
    this.lastPrice = 0,
    this.change = 0,
    this.percentChange = 0,
    this.volume = 0,
    this.openInterest = 0,
    this.changeOI,
    this.bid = 0,
    this.ask = 0,
    this.impliedVolatility = 0,
    this.inTheMoney = false,
    this.expiration,
  });

  final String type;
  final String? contractSymbol;
  final double strike;
  final double lastPrice;
  final double change;
  final double percentChange;
  final double volume;
  final double openInterest;
  final double? changeOI;
  final double bid;
  final double ask;
  final double impliedVolatility;
  final bool inTheMoney;
  final String? expiration;

  bool get isCall => type.toUpperCase() == 'CALL';
  bool get isPut => type.toUpperCase() == 'PUT';

  factory OptionContract.fromJson(Map<String, dynamic> json) {
    return OptionContract(
      type: (json['type'] as String? ?? 'CALL').toUpperCase(),
      contractSymbol: json['contractSymbol'] as String?,
      strike: _toDouble(json['strike']) ?? 0,
      lastPrice: _toDouble(json['lastPrice']) ?? 0,
      change: _toDouble(json['change']) ?? 0,
      percentChange: _toDouble(json['percentChange']) ?? 0,
      volume: _toDouble(json['volume']) ?? 0,
      openInterest: _toDouble(json['openInterest']) ?? 0,
      changeOI: _toDouble(json['changeOI']),
      bid: _toDouble(json['bid']) ?? 0,
      ask: _toDouble(json['ask']) ?? 0,
      impliedVolatility: _toDouble(json['impliedVolatility']) ?? 0,
      inTheMoney: json['inTheMoney'] as bool? ?? false,
      expiration: json['expiration'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': type,
        'contractSymbol': contractSymbol,
        'strike': strike,
        'lastPrice': lastPrice,
        'change': change,
        'percentChange': percentChange,
        'volume': volume,
        'openInterest': openInterest,
        'changeOI': changeOI,
        'bid': bid,
        'ask': ask,
        'impliedVolatility': impliedVolatility,
        'inTheMoney': inTheMoney,
        'expiration': expiration,
      };

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
