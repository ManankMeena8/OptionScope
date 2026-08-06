import 'package:flutter/foundation.dart';
import 'package:frontend/models/option_chain.dart';
import 'package:frontend/models/pcr_result.dart';
import 'package:frontend/models/scanner_result.dart';
import 'package:frontend/models/support_resistance.dart';
import 'package:frontend/services/market_data_service.dart';
import 'package:frontend/utils/api_exception.dart';
import 'package:frontend/utils/validators.dart';
import 'package:frontend/utils/view_state.dart';

/// Holds the active ticker session and market-data payloads from the backend.
class MarketDataProvider extends ChangeNotifier {
  MarketDataProvider({required MarketDataService marketDataService})
      : _marketDataService = marketDataService;

  final MarketDataService _marketDataService;

  String? _ticker;
  String? _selectedExpiry;
  ViewState _state = ViewState.initial;
  String? _errorMessage;

  OptionChain? optionChain;
  PcrResult? pcrResult;
  SupportResistance? supportResistance;
  ScannerResult? scannerResult;

  String? get ticker => _ticker;
  String? get selectedExpiry => _selectedExpiry;
  ViewState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get hasTicker => _ticker != null && _ticker!.isNotEmpty;

  void selectTicker(String ticker, {String? expiry}) {
    final normalized = Validators.normalizeTicker(ticker);
    _ticker = normalized;
    _selectedExpiry = expiry;
    optionChain = null;
    pcrResult = null;
    supportResistance = null;
    scannerResult = null;
    _errorMessage = null;
    _state = ViewState.initial;
    notifyListeners();
  }

  void selectExpiry(String? expiry) {
    _selectedExpiry = expiry;
    notifyListeners();
  }

  void clear() {
    _ticker = null;
    _selectedExpiry = null;
    optionChain = null;
    pcrResult = null;
    supportResistance = null;
    scannerResult = null;
    _errorMessage = null;
    _state = ViewState.initial;
    notifyListeners();
  }

  Future<void> load({String? expiry}) async {
    if (!hasTicker) {
      _state = ViewState.initial;
      notifyListeners();
      return;
    }

    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final resolvedExpiry = expiry ?? _selectedExpiry;

      final results = await Future.wait<Object>([
        _marketDataService.fetchOptionChain(_ticker!, expiry: resolvedExpiry),
        _marketDataService.fetchPcr(_ticker!, expiry: resolvedExpiry),
        _marketDataService.fetchSupportResistance(
          _ticker!,
          expiry: resolvedExpiry,
        ),
        _marketDataService.fetchScanner(_ticker!, expiry: resolvedExpiry),
      ]);

      optionChain = results[0] as OptionChain;
      pcrResult = results[1] as PcrResult;
      supportResistance = results[2] as SupportResistance;
      scannerResult = results[3] as ScannerResult;
      _selectedExpiry = optionChain?.selectedExpiry ?? resolvedExpiry;

      _state = (optionChain?.isEmpty ?? true) ? ViewState.empty : ViewState.ready;
    } on ApiException catch (error) {
      _state = ViewState.error;
      _errorMessage = error.message;
      if (kDebugMode) {
        debugPrint('MarketDataProvider.load failed: $error');
      }
    } catch (error) {
      _state = ViewState.error;
      _errorMessage = 'Unable to load market data. Please try again.';
      if (kDebugMode) {
        debugPrint('MarketDataProvider.load failed: $error');
      }
    }
    notifyListeners();
  }
}
