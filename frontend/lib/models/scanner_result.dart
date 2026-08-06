class ContractHighlight {
  const ContractHighlight({
    required this.type,
    this.contractSymbol,
    required this.strike,
    this.openInterest = 0,
    this.volume = 0,
    this.lastPrice = 0,
    this.impliedVolatility = 0,
    this.inTheMoney = false,
    this.averageVolume,
    this.spikeRatio,
    this.averageOI,
    this.buildupRatio,
  });

  final String type;
  final String? contractSymbol;
  final double strike;
  final double openInterest;
  final double volume;
  final double lastPrice;
  final double impliedVolatility;
  final bool inTheMoney;
  final double? averageVolume;
  final double? spikeRatio;
  final double? averageOI;
  final double? buildupRatio;

  factory ContractHighlight.fromJson(Map<String, dynamic> json) {
    return ContractHighlight(
      type: (json['type'] as String? ?? '').toUpperCase(),
      contractSymbol: json['contractSymbol'] as String?,
      strike: (json['strike'] as num?)?.toDouble() ?? 0,
      openInterest: (json['openInterest'] as num?)?.toDouble() ?? 0,
      volume: (json['volume'] as num?)?.toDouble() ?? 0,
      lastPrice: (json['lastPrice'] as num?)?.toDouble() ?? 0,
      impliedVolatility: (json['impliedVolatility'] as num?)?.toDouble() ?? 0,
      inTheMoney: json['inTheMoney'] as bool? ?? false,
      averageVolume: (json['averageVolume'] as num?)?.toDouble(),
      spikeRatio: (json['spikeRatio'] as num?)?.toDouble(),
      averageOI: (json['averageOI'] as num?)?.toDouble(),
      buildupRatio: (json['buildupRatio'] as num?)?.toDouble(),
    );
  }
}

class ScannerSummary {
  const ScannerSummary({
    required this.signal,
    this.bullishScore = 0,
    this.bearishScore = 0,
    this.signals = const [],
  });

  final String signal;
  final int bullishScore;
  final int bearishScore;
  final List<String> signals;

  factory ScannerSummary.fromJson(Map<String, dynamic> json) {
    return ScannerSummary(
      signal: json['signal'] as String? ?? 'Neutral',
      bullishScore: json['bullishScore'] as int? ?? 0,
      bearishScore: json['bearishScore'] as int? ?? 0,
      signals: (json['signals'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class ScannerResult {
  const ScannerResult({
    required this.ticker,
    this.selectedExpiry,
    this.currentPrice,
    this.highestCallOI,
    this.highestPutOI,
    this.highestVolume,
    this.volumeSpikes = const [],
    this.oiBuildups = const [],
    this.support,
    this.resistance,
    this.pcr,
    this.scannerSummary,
  });

  final String ticker;
  final String? selectedExpiry;
  final double? currentPrice;
  final ContractHighlight? highestCallOI;
  final ContractHighlight? highestPutOI;
  final ContractHighlight? highestVolume;
  final List<ContractHighlight> volumeSpikes;
  final List<ContractHighlight> oiBuildups;
  final ContractHighlight? support;
  final ContractHighlight? resistance;
  final double? pcr;
  final ScannerSummary? scannerSummary;

  factory ScannerResult.fromJson(Map<String, dynamic> json) {
    final highestOI = json['highestOI'] as Map<String, dynamic>?;
    final volumeSpike = json['volumeSpike'] as Map<String, dynamic>?;
    final oiBuildup = json['oiBuildup'] as Map<String, dynamic>?;

    ContractHighlight? parseHighlight(dynamic value) {
      if (value is Map<String, dynamic>) {
        return ContractHighlight.fromJson(value);
      }
      return null;
    }

    return ScannerResult(
      ticker: (json['ticker'] as String? ?? '').toUpperCase(),
      selectedExpiry: json['selectedExpiry'] as String?,
      currentPrice: (json['currentPrice'] as num?)?.toDouble(),
      highestCallOI: parseHighlight(highestOI?['highestCallOI']),
      highestPutOI: parseHighlight(highestOI?['highestPutOI']),
      highestVolume: parseHighlight(json['highestVolume']),
      volumeSpikes: (volumeSpike?['spikes'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ContractHighlight.fromJson)
          .toList(),
      oiBuildups: (oiBuildup?['buildups'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ContractHighlight.fromJson)
          .toList(),
      support: parseHighlight(json['support']),
      resistance: parseHighlight(json['resistance']),
      pcr: (json['pcr'] as num?)?.toDouble(),
      scannerSummary: json['scannerSummary'] is Map<String, dynamic>
          ? ScannerSummary.fromJson(
              json['scannerSummary'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}
