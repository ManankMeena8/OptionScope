import 'package:frontend/models/option_contract.dart';
import 'package:frontend/models/quote.dart';

class OptionChainRow {
  const OptionChainRow({
    required this.strike,
    this.call,
    this.put,
  });

  final double strike;
  final OptionContract? call;
  final OptionContract? put;

  factory OptionChainRow.fromJson(Map<String, dynamic> json) {
    return OptionChainRow(
      strike: (json['strike'] as num?)?.toDouble() ?? 0,
      call: json['call'] is Map<String, dynamic>
          ? OptionContract.fromJson(json['call'] as Map<String, dynamic>)
          : null,
      put: json['put'] is Map<String, dynamic>
          ? OptionContract.fromJson(json['put'] as Map<String, dynamic>)
          : null,
    );
  }
}

class OptionChain {
  const OptionChain({
    required this.ticker,
    required this.quote,
    this.expiryDates = const [],
    this.selectedExpiry,
    this.strikes = const [],
    this.calls = const [],
    this.puts = const [],
    this.chain = const [],
  });

  final String ticker;
  final Quote quote;
  final List<String> expiryDates;
  final String? selectedExpiry;
  final List<double> strikes;
  final List<OptionContract> calls;
  final List<OptionContract> puts;
  final List<OptionChainRow> chain;

  bool get isEmpty => calls.isEmpty && puts.isEmpty;

  factory OptionChain.fromJson(Map<String, dynamic> json) {
    final quoteJson = json['quote'] is Map<String, dynamic>
        ? json['quote'] as Map<String, dynamic>
        : <String, dynamic>{
            'symbol': json['ticker'],
            'currentPrice': json['currentPrice'],
            'change': json['change'],
            'changePercent': json['changePercent'],
            'currency': json['currency'],
            'shortName': json['shortName'],
            'marketState': json['marketState'],
          };

    return OptionChain(
      ticker: (json['ticker'] as String? ?? '').toUpperCase(),
      quote: Quote.fromJson(quoteJson),
      expiryDates: (json['expiryDates'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      selectedExpiry: json['selectedExpiry'] as String?,
      strikes: (json['strikes'] as List<dynamic>? ?? [])
          .map((e) => (e as num).toDouble())
          .toList(),
      calls: (json['calls'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(OptionContract.fromJson)
          .toList(),
      puts: (json['puts'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(OptionContract.fromJson)
          .toList(),
      chain: (json['chain'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(OptionChainRow.fromJson)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'ticker': ticker,
        'quote': quote.toJson(),
        'expiryDates': expiryDates,
        'selectedExpiry': selectedExpiry,
        'strikes': strikes,
        'calls': calls.map((c) => c.toJson()).toList(),
        'puts': puts.map((p) => p.toJson()).toList(),
      };
}
