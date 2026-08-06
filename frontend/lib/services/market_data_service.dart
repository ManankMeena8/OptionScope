import 'package:frontend/models/option_chain.dart';
import 'package:frontend/models/pcr_result.dart';
import 'package:frontend/models/scanner_result.dart';
import 'package:frontend/models/support_resistance.dart';

/// Contract for remote market-data API calls.
///
/// Concrete HTTP implementation will be added during backend integration.
abstract class MarketDataService {
  Future<OptionChain> fetchOptionChain(String ticker, {String? expiry});

  Future<PcrResult> fetchPcr(String ticker, {String? expiry});

  Future<SupportResistance> fetchSupportResistance(
    String ticker, {
    String? expiry,
  });

  Future<ScannerResult> fetchScanner(String ticker, {String? expiry});
}
