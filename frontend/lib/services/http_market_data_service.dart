import 'package:frontend/models/option_chain.dart';
import 'package:frontend/models/pcr_result.dart';
import 'package:frontend/models/scanner_result.dart';
import 'package:frontend/models/support_resistance.dart';
import 'package:frontend/services/api_client.dart';
import 'package:frontend/services/market_data_service.dart';

/// HTTP implementation of [MarketDataService] against the Node backend.
class HttpMarketDataService implements MarketDataService {
  HttpMarketDataService({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  @override
  Future<OptionChain> fetchOptionChain(String ticker, {String? expiry}) async {
    final data = await _api.get(
      '/api/options/${Uri.encodeComponent(ticker)}',
      query: _expiryQuery(expiry),
    );
    return OptionChain.fromJson(data);
  }

  @override
  Future<PcrResult> fetchPcr(String ticker, {String? expiry}) async {
    final data = await _api.get(
      '/api/pcr/${Uri.encodeComponent(ticker)}',
      query: _expiryQuery(expiry),
    );
    return PcrResult.fromJson(data);
  }

  @override
  Future<SupportResistance> fetchSupportResistance(
    String ticker, {
    String? expiry,
  }) async {
    final data = await _api.get(
      '/api/support-resistance/${Uri.encodeComponent(ticker)}',
      query: _expiryQuery(expiry),
    );
    return SupportResistance.fromJson(data);
  }

  @override
  Future<ScannerResult> fetchScanner(String ticker, {String? expiry}) async {
    final data = await _api.get(
      '/api/scanner/${Uri.encodeComponent(ticker)}',
      query: _expiryQuery(expiry),
    );
    return ScannerResult.fromJson(data);
  }

  Map<String, String>? _expiryQuery(String? expiry) {
    if (expiry == null || expiry.isEmpty) return null;
    return {'expiry': expiry};
  }
}
