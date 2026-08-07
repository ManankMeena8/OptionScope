class WatchlistItem {
  const WatchlistItem({
    required this.ticker,
    this.addedAt,
  });

  final String ticker;
  final DateTime? addedAt;

  factory WatchlistItem.fromJson(Map<String, dynamic> json) {
    return WatchlistItem(
      ticker: (json['ticker'] as String).toUpperCase(),
      addedAt: json['addedAt'] != null
          ? DateTime.tryParse(json['addedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'ticker': ticker,
        'addedAt': (addedAt ?? DateTime.now()).toIso8601String(),
      };

  WatchlistItem copyWith({String? ticker, DateTime? addedAt}) {
    return WatchlistItem(
      ticker: ticker ?? this.ticker,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}
