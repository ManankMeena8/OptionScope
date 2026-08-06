class PcrInterpretation {
  const PcrInterpretation({
    required this.bias,
    required this.description,
  });

  final String bias;
  final String description;

  factory PcrInterpretation.fromJson(Map<String, dynamic> json) {
    return PcrInterpretation(
      bias: json['bias'] as String? ?? 'Neutral',
      description: json['description'] as String? ?? '',
    );
  }
}

class PcrResult {
  const PcrResult({
    required this.ticker,
    required this.pcr,
    this.selectedExpiry,
    this.currentPrice,
    this.totalCallOI = 0,
    this.totalPutOI = 0,
    this.interpretation,
  });

  final String ticker;
  final double pcr;
  final String? selectedExpiry;
  final double? currentPrice;
  final double totalCallOI;
  final double totalPutOI;
  final PcrInterpretation? interpretation;

  factory PcrResult.fromJson(Map<String, dynamic> json) {
    return PcrResult(
      ticker: (json['ticker'] as String? ?? '').toUpperCase(),
      pcr: (json['pcr'] as num?)?.toDouble() ?? 0,
      selectedExpiry: json['selectedExpiry'] as String?,
      currentPrice: (json['currentPrice'] as num?)?.toDouble(),
      totalCallOI: (json['totalCallOI'] as num?)?.toDouble() ?? 0,
      totalPutOI: (json['totalPutOI'] as num?)?.toDouble() ?? 0,
      interpretation: json['interpretation'] is Map<String, dynamic>
          ? PcrInterpretation.fromJson(
              json['interpretation'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}
